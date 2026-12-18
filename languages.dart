/// Languages the user can pick in Settings: code -> name written in that language.
/// Urdu text is shown when lang is 'ur', Arabic when 'ar', and so on.
/// A language without its own translation falls back to English text.
const Map<String, String> kAppLanguages = <String, String>{
  'ur': 'اردو',
  'ar': 'العربية',
  'en': 'English',
  'hi': 'हिन्दी',
  'bn': 'বাংলা',
  'pa': 'ਪੰਜਾਬੀ',
  'ps': 'پښتو',
  'sd': 'سنڌي',
  'fa': 'فارسی',
  'tr': 'Türkçe',
  'id': 'Bahasa Indonesia',
  'ms': 'Bahasa Melayu',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'pt': 'Português',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'ru': 'Русский',
  'sw': 'Kiswahili',
  'ha': 'Hausa',
  'zh': '中文',
  'ja': '日本語',
  'ko': '한국어',
};

/// Languages written right-to-left.
const Set<String> kRtlLanguages = <String>{'ur', 'ar', 'fa', 'ps', 'sd'};
