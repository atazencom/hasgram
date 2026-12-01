import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import '../data/app_store.dart';
import '../data/models.dart';

const alarmsKey = 'alarms_v1';
const alarmTask = 'hasgram-alarm-kontrol';

/// iOS BGTaskScheduler kimliği (Info.plist BGTaskSchedulerPermittedIdentifiers + AppDelegate ile aynı).
const iosAlarmTask = 'tr.com.hasgram.app.alarm';

bool get _bgSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
String get _taskName => _isIOS ? iosAlarmTask : alarmTask;

/// Alarm yapılabilen kalemler (satış fiyatı izlenir).
const alarmItems = <String, String>{
  'gram': 'Gram Altın',
  'ceyrek': 'Çeyrek Altın',
  'yarim': 'Yarım Altın',
  'tam': 'Tam Altın',
  'has': 'Has Altın',
  'gumus': 'Gram Gümüş',
  'usd': 'Dolar',
};

class PriceAlarm {
  const PriceAlarm({
    required this.id,
    required this.key,
    required this.above,
    required this.target,
    this.active = true,
    this.firedAt,
  });
  final String id, key;
  final bool above, active;
  final double target;
  final DateTime? firedAt;

  String get label => alarmItems[key] ?? key;

  bool hits(double price) =>
      price > 0 && (above ? price >= target : price <= target);

  PriceAlarm copyWith({bool? active, DateTime? firedAt}) => PriceAlarm(
    id: id,
    key: key,
    above: above,
    target: target,
    active: active ?? this.active,
    firedAt: firedAt ?? this.firedAt,
  );

  factory PriceAlarm.fromJson(Map<String, dynamic> j) => PriceAlarm(
    id: '${j['id']}',
    key: '${j['key']}',
    above: j['above'] == true,
    target: (j['target'] as num?)?.toDouble() ?? 0,
    active: j['active'] != false,
    firedAt: DateTime.tryParse('${j['firedAt'] ?? ''}'),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'key': key,
    'above': above,
    'target': target,
    'active': active,
    if (firedAt != null) 'firedAt': firedAt!.toIso8601String(),
  };
}

List<PriceAlarm> readAlarms(SharedPreferences prefs) {
  try {
    return (jsonDecode(prefs.getString(alarmsKey) ?? '[]') as List)
        .map((e) => PriceAlarm.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  } catch (_) {
    return [];
  }
}

Future<void> writeAlarms(SharedPreferences prefs, List<PriceAlarm> list) =>
    prefs.setString(
      alarmsKey,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );

/// Fiyata göre tetiklenen alarmları bulur; tetiklenenler tek seferlik kapanır.
({List<PriceAlarm> updated, List<PriceAlarm> fired}) evaluateAlarms(
  List<PriceAlarm> list,
  PriceSnapshot p,
  DateTime now,
) {
  final fired = <PriceAlarm>[];
  final updated = [
    for (final a in list)
      if (a.active && a.hits(p.sellFor(a.key)))
        () {
          final f = a.copyWith(active: false, firedAt: now);
          fired.add(f);
          return f;
        }()
      else
        a,
  ];
  return (updated: updated, fired: fired);
}

final _money = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '',
  decimalDigits: 2,
);
String _tl(double v) => '${_money.format(v).trim()} ₺';

final notifications = FlutterLocalNotificationsPlugin();
bool _notifReady = false;

Future<void> initNotifications() async {
  if (_notifReady) return;
  await notifications.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );
  _notifReady = true;
}

Future<bool> requestNotificationPermission() async {
  await initNotifications();
  final android = notifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  final ios = notifications
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  return await android?.requestNotificationsPermission() ??
      await ios?.requestPermissions(alert: true, sound: true) ??
      true;
}

Future<void> notifyFired(List<PriceAlarm> fired, PriceSnapshot p) async {
  if (fired.isEmpty) return;
  await initNotifications();
  for (final a in fired) {
    final now = p.sellFor(a.key);
    await notifications.show(
      id: a.id.hashCode & 0x7fffffff,
      title: '${a.label} ${a.above ? 'yükseldi' : 'düştü'}',
      body:
          'Şu an ${_tl(now)} · hedefin ${_tl(a.target)} ${a.above ? 've üstü' : 've altı'}',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'fiyat_alarmi',
          'Fiyat alarmları',
          channelDescription: 'Belirlediğin fiyata gelince haber verir.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}

/// Uygulama açıkken her fiyat yenilemesinde çağrılır.
Future<void> checkAlarmsNow(SharedPreferences prefs, PriceSnapshot p) async {
  final list = readAlarms(prefs);
  if (!list.any((a) => a.active)) return;
  final r = evaluateAlarms(list, p, DateTime.now());
  if (r.fired.isEmpty) return;
  await writeAlarms(prefs, r.updated);
  await notifyFired(r.fired, p);
}

/// Arka planda çalışır: Android WorkManager ~15 dk; iOS BGAppRefreshTask (zamanı iOS belirler).
@pragma('vm:entry-point')
void alarmCallbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (!readAlarms(prefs).any((a) => a.active)) return true;
      final repo = PriceRepository(
        prefs,
        dio: Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        ),
      );
      var p = await repo.fetch();
      final city = prefs.getString(CityNotifier.key) ?? '';
      if (city.isNotEmpty) {
        p = p.withCity((await repo.fetchCities())[city]);
      }
      await checkAlarmsNow(prefs, p);
      return true;
    } catch (e) {
      debugPrint('alarm kontrol hatası: $e');
      return false;
    }
  });
}

Future<void> initBackgroundAlarms() async {
  if (!_bgSupported) return;
  try {
    await Workmanager().initialize(alarmCallbackDispatcher);
  } catch (e) {
    debugPrint('workmanager başlatılamadı: $e');
  }
}

Future<void> syncBackgroundTask(List<PriceAlarm> list) async {
  if (!_bgSupported) return;
  try {
    if (list.any((a) => a.active)) {
      await Workmanager().registerPeriodicTask(
        _taskName,
        _taskName,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } else {
      await Workmanager().cancelByUniqueName(_taskName);
    }
  } catch (e) {
    debugPrint('arka plan görevi ayarlanamadı: $e');
  }
}

class AlarmsNotifier extends StateNotifier<List<PriceAlarm>> {
  AlarmsNotifier(this.prefs) : super(readAlarms(prefs));
  final SharedPreferences prefs;

  Future<void> _save(List<PriceAlarm> v) async {
    state = v;
    await writeAlarms(prefs, v);
    await syncBackgroundTask(v);
  }

  Future<void> add(String key, bool above, double target) => _save([
    ...state,
    PriceAlarm(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      key: key,
      above: above,
      target: target,
    ),
  ]);

  Future<void> remove(String id) =>
      _save(state.where((a) => a.id != id).toList());

  Future<void> toggle(String id, bool on) =>
      _save([for (final a in state) a.id == id ? a.copyWith(active: on) : a]);

  void reload() => state = readAlarms(prefs);
}

final alarmsProvider = StateNotifierProvider<AlarmsNotifier, List<PriceAlarm>>(
  (ref) => AlarmsNotifier(ref.watch(sharedPreferencesProvider)),
);
