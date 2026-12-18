import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart' show rootBundle;
import 'i18n.dart';
import 'native.dart';

/// Quran text: Tanzil Project (tanzil.net), Uthmani Minimal, CC BY 3.0.
/// The text is shown exactly as published; it is not changed.
const String kQuranAsset = 'assets/quran/quran_uthmani.txt';
const String kTanzilUrl = 'https://tanzil.net';

const List<String> kSuraNames = <String>[
  'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال',
  'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف',
  'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص',
  'العنكبوت', 'الروم', 'لقمان', 'السجدة', 'الأحزاب', 'سبإ', 'فاطر', 'يس', 'الصافات', 'ص',
  'الزمر', 'غافر', 'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح',
  'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن', 'الواقعة', 'الحديد',
  'المجادلة', 'الحشر', 'الممتحنة', 'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم',
  'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان',
  'المرسلات', 'النبإ', 'النازعات', 'عبس', 'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج',
  'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد', 'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين',
  'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر', 'العصر', 'الهمزة',
  'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر', 'المسد', 'الإخلاص', 'الفلق', 'الناس',
];

class Ayah {
  final int sura;
  final int no;
  final String text;
  const Ayah(this.sura, this.no, this.text);
}

class QuranData {
  static Map<int, List<Ayah>>? _cache;

  /// Reads the bundled text once and groups the ayahs by surah number (1 to 114).
  static Future<Map<int, List<Ayah>>> load() async {
    final Map<int, List<Ayah>>? done = _cache;
    if (done != null) return done;
    final String raw = await rootBundle.loadString(kQuranAsset);
    final Map<int, List<Ayah>> m = <int, List<Ayah>>{};
    for (final String line in raw.split('\n')) {
      final String t = line.trim();
      if (t.isEmpty || t.startsWith('#')) continue;
      final List<String> p = t.split('|');
      if (p.length != 3) continue;
      final int s = int.tryParse(p[0]) ?? 0;
      final int n = int.tryParse(p[1]) ?? 0;
      if (s == 0 || n == 0) continue;
      m.putIfAbsent(s, () => <Ayah>[]).add(Ayah(s, n, p[2]));
    }
    _cache = m;
    return m;
  }
}

/// List of the 114 surahs. Tap one to read it.
class QuranIndexScreen extends StatelessWidget {
  const QuranIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قرآن مجید'),
        actions: <Widget>[
          IconButton(
            tooltip: 'تنزیل پر کھولیں',
            icon: const Icon(Icons.open_in_new),
            onPressed: () => Native.openUrl(kTanzilUrl),
          ),
        ],
      ),
      body: FutureBuilder<Map<int, List<Ayah>>>(
        future: QuranData.load(),
        builder: (BuildContext context, AsyncSnapshot<Map<int, List<Ayah>>> snap) {
          if (!snap.hasData) {
            if (snap.hasError) return const Center(child: Text('قرآن کا متن لوڈ نہیں ہو سکا'));
            return const Center(child: CircularProgressIndicator());
          }
          final Map<int, List<Ayah>> data = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: kSuraNames.length,
            itemBuilder: (BuildContext context, int i) {
              final int sura = i + 1;
              final int count = data[sura]?.length ?? 0;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('$sura')),
                  title: Text(kSuraNames[i], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  subtitle: Text('$count آیات'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (BuildContext _) => SurahScreen(sura: sura)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// One surah: every ayah with its number, Arabic text only.
class SurahScreen extends StatelessWidget {
  final int sura;
  const SurahScreen({super.key, required this.sura});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('سورۃ ${kSuraNames[sura - 1]}')),
      body: FutureBuilder<Map<int, List<Ayah>>>(
        future: QuranData.load(),
        builder: (BuildContext context, AsyncSnapshot<Map<int, List<Ayah>>> snap) {
          if (!snap.hasData) {
            if (snap.hasError) return const Center(child: Text('قرآن کا متن لوڈ نہیں ہو سکا'));
            return const Center(child: CircularProgressIndicator());
          }
          final List<Ayah> list = snap.data![sura] ?? <Ayah>[];
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            children: <Widget>[
              for (final Ayah a in list)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          CircleAvatar(radius: 14, child: Text('${a.no}', style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SelectableText(
                              a.text,
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 24, height: 2.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'قرآن کا متن: Tanzil Project (tanzil.net)، لائسنس CC BY 3.0',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
              TextButton(
                onPressed: () => Native.openUrl(kTanzilUrl),
                child: const Text('tanzil.net کھولیں'),
              ),
            ],
          );
        },
      ),
    );
  }
}
