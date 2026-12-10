import 'package:flutter/material.dart' hide Text;
import 'common.dart';
import 'i18n.dart';
import 'local.dart';
import 'native.dart';
import 'prayer.dart';
import 'ui_tracker.dart';

/// Which prayers ring. Times are scheduled for the next 7 days.
class PrayerAlarms {
  static Map<String, bool>? _cache;

  static Future<Map<String, bool>> load() async {
    final Map<String, bool>? c = _cache;
    if (c != null) return c;
    final Map<String, bool> m = <String, bool>{};
    try {
      final dynamic j = await Local.readJson('alarms.json');
      if (j is Map) {
        j.forEach((dynamic k, dynamic v) => m[k.toString()] = v == true);
      }
    } catch (_) {}
    for (final String k in kPrayerKeys) {
      if (!m.containsKey(k)) m[k] = true;
    }
    _cache = m;
    return m;
  }

  static bool isOn(String key) => _cache?[key] ?? false;

  static Future<void> setOn(String key, bool v) async {
    final Map<String, bool> m = await load();
    m[key] = v;
    try {
      await Local.writeJson('alarms.json', m);
    } catch (_) {}
    await reschedule();
  }

  static Future<void> reschedule() async {
    final Map<String, bool> m = await load();
    if (!prayer.hasPlace) return;
    for (int id = 1; id <= 40; id++) {
      await Native.cancelAlarm(id);
    }
    final DateTime now = DateTime.now();
    int id = 0;
    for (int d = 0; d < 7; d++) {
      final DateTime day = DateTime(now.year, now.month, now.day + d);
      final DayTimes? t = prayer.times(day);
      if (t == null) return;
      final Map<String, DateTime?> at = <String, DateTime?>{
        'fajr': t.fajr,
        'dhuhr': t.dhuhr,
        'asr': t.asr,
        'maghrib': t.maghrib,
        'isha': t.isha,
      };
      for (final String k in kPrayerKeys) {
        id++;
        if (m[k] != true) continue;
        final DateTime? when = at[k];
        if (when == null || !when.isAfter(now)) continue;
        await Native.setAlarm(id, when.millisecondsSinceEpoch, '${kPrayerNames[k]} کا وقت ہو گیا');
      }
    }
  }
}

DateTime? _timeFor(String k) {
  if (!prayer.hasPlace) return null;
  final DayTimes? t = prayer.times(DateTime.now());
  if (t == null) return null;
  switch (k) {
    case 'fajr':
      return t.fajr;
    case 'dhuhr':
      return t.dhuhr;
    case 'asr':
      return t.asr;
    case 'maghrib':
      return t.maghrib;
    default:
      return t.isha;
  }
}

/// Big yellow folder on the home page.
class PrayerFolderCard extends StatelessWidget {
  const PrayerFolderCard({super.key});

  static List<Widget> timeRows() {
    final DayTimes? t = prayer.hasPlace ? prayer.times(DateTime.now()) : null;
    if (t == null) {
      return <Widget>[
        const Text('اوقات دیکھنے کے لیے شہر منتخب کریں', style: TextStyle(fontSize: 13, color: Color(0xFF4A3500))),
      ];
    }
    final List<MapEntry<String, DateTime>> rows = <MapEntry<String, DateTime>>[
      MapEntry<String, DateTime>('فجر', t.fajr),
      MapEntry<String, DateTime>('ظہر', t.dhuhr),
      MapEntry<String, DateTime>('عصر', t.asr),
      MapEntry<String, DateTime>('مغرب', t.maghrib),
      MapEntry<String, DateTime>('عشاء', t.isha),
    ];
    return rows
        .map((MapEntry<String, DateTime> e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(e.key, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF2B1D00))),
                  ),
                  Text(clock12(e.value), style: const TextStyle(fontSize: 17, color: Color(0xFF2B1D00))),
                ],
              ),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5C518),
      borderRadius: BorderRadius.circular(22),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (BuildContext _) => const PrayerFolderScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
            Row(
            children: <Widget>[
              const Icon(Icons.folder, size: 46, color: Color(0xFF3B2A00)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text('رجال الفجر',
                        style: TextStyle(fontSize: 38, fontWeight: FontWeight.bold, color: Color(0xFF2B1D00))),
                    const SizedBox(height: 4),
                    const Text('پانچوں نمازوں کے اوقات اور الارم',
                        style: TextStyle(fontSize: 14, color: Color(0xFF4A3500))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: Color(0xFF2B1D00)),
            ],
          ),
          const SizedBox(height: 12),
          ...PrayerFolderCard.timeRows(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The folder: all five prayers with time and alarm switch.
class PrayerFolderScreen extends StatefulWidget {
  const PrayerFolderScreen({super.key});

  @override
  State<PrayerFolderScreen> createState() => _PrayerFolderScreenState();
}

class _PrayerFolderScreenState extends State<PrayerFolderScreen> {
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    PrayerAlarms.load().then((_) {
      if (mounted) setState(() => loaded = true);
    });
  }

  Future<void> _toggle(String k, bool v) async {
    await PrayerAlarms.setOn(k, v);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('رجال الفجر'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF5C518), borderRadius: BorderRadius.circular(18)),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('رجال الفجر',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF2B1D00))),
                SizedBox(height: 4),
                Text('پانچوں نمازوں کے اوقات اور الارم', style: TextStyle(color: Color(0xFF4A3500))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF3C4), borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text('الارم بجنے کے لیے فون کی نوٹیفکیشن کی اجازت دیں۔',
                      style: const TextStyle(height: 1.7, color: Color(0xFF4E342E))),
                ),
                TextButton(
                  onPressed: () async {
                    await Native.askNotif();
                    await PrayerAlarms.reschedule();
                  },
                  child: const Text('اجازت دیں'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!prayer.hasPlace)
            Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text('پہلے نماز کے اوقات میں شہر منتخب کریں۔', style: TextStyle(color: kMuted)),
            ),
          if (loaded)
            for (final String k in kPrayerKeys)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: kCardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: SwitchListTile(
                  value: PrayerAlarms.isOn(k),
                  onChanged: (bool v) => _toggle(k, v),
                  secondary: Icon(kPrayerIcons[k], color: const Color(0xFF0B5D4B), size: 30),
                  title: Text(kPrayerNames[k]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  subtitle: Text(
                    _timeFor(k) == null ? '—' : clock12(_timeFor(k)!),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
