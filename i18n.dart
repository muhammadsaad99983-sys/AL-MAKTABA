import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'i18n_data.dart';
import 'i18n_extra.dart';
import 'settings.dart';

/// Translates an Urdu UI string into the chosen app language.
/// Urdu is the source language, so Urdu returns the text unchanged.
String tr(String ur) {
  final String l = settings.lang;
  if (l == 'ur') return ur;
  final Map<String, String> d = l == 'ar' ? kAr : kEn;
  return d[ur] ?? (l == 'ar' ? kArExtra : kEnExtra)[ur] ?? ur;
}

/// Same as tr(), then replaces every %s with the given values in order.
String tf(String key, List<Object?> args) {
  String s = tr(key);
  for (final Object? a in args) {
    s = s.replaceFirst('%s', '$a');
  }
  return s;
}

/// Font family used for Urdu text (Noto Nastaliq Urdu, bundled in assets/fonts).
const String kUrduFont = 'NotoNastaliq';

// Letters that appear in Urdu but not in Arabic.
const Set<int> _urduOnlyChars = <int>{
  0x06CC, 0x06A9, 0x06C1, 0x06D2, 0x06BA, 0x0679, 0x0688, 0x0691,
  0x06AF, 0x0686, 0x067E, 0x0698, 0x06BE, 0x06D3, 0x06C3,
};

// Letters that appear in Arabic (Quran, hadith) but not in Urdu.
const Set<int> _arabicOnlyChars = <int>{0x064A, 0x0643, 0x0629, 0x0649};

/// True when the text is mostly Urdu (so it should use Nastaliq).
/// Arabic text (Quran, dua) is left alone and keeps the normal Arabic font.
bool isUrduText(String s) {
  int u = 0;
  int a = 0;
  for (final int c in s.runes) {
    if (_urduOnlyChars.contains(c)) {
      u++;
    } else if (_arabicOnlyChars.contains(c)) {
      a++;
    }
  }
  return u > 0 && u >= a;
}

/// Returns the style with the Nastaliq font for Urdu text, unchanged otherwise.
TextStyle? urStyle(String s, TextStyle? style) {
  if (!isUrduText(s)) return style;
  return (style ?? const TextStyle()).copyWith(fontFamily: kUrduFont);
}

/// Drop-in replacement for Flutter's Text that translates automatically.
class Text extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  @override
  Widget build(BuildContext context) {
    final String shown = tr(data);
    return m.Text(
      shown,
      style: urStyle(shown, style),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}

/// Forces every widget to rebuild (used after language / theme changes).
void rebuildEverything() {
  final Element? root = WidgetsBinding.instance.rootElement;
  if (root == null) return;
  void visit(Element e) {
    e.markNeedsBuild();
    e.visitChildren(visit);
  }

  root.visitChildren(visit);
}
