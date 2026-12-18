import '../models.dart';
class LocalNlu {
  static ParsedCommand? parse(String cmd) {
    final t = cmd.toLowerCase().trim();
    bool has(List<String> keys) => keys.any((k) => t.contains(k));
    if (has(['ارجع', 'رجع', 'back'])) return ParsedCommand('back');
    if (has(['الرئيسية', 'الهوم', 'home'])) return ParsedCommand('home');
    if (has(['التطبيقات المفتوحة', 'recent'])) return ParsedCommand('recents');
    if (has(['كشاف', 'فلاش', 'torch'])) return ParsedCommand('flashlight', value: has(['اطفي', 'اقفل', 'off']) ? 'off' : 'on');
    if (has(['وسّع الصوت', 'زود الصوت'])) return ParsedCommand('volume', value: 'up');
    if (has(['وطّي الصوت', 'قلل الصوت'])) return ParsedCommand('volume', value: 'down');
    if (has(['اكتم الصوت', 'اسكت'])) return ParsedCommand('volume', value: 'mute');
    if (has(['الاعدادات', 'الإعدادات', 'الضبط', 'settings'])) { final v = has(['واي فاي', 'ويفي', 'wifi']) ? 'wifi' : has(['بلوتوث', 'bluetooth']) ? 'bluetooth' : has(['بطارية', 'battery']) ? 'battery' : 'general'; return ParsedCommand('settings', value: v); }
    if (has(['منبه', 'رنين', 'alarm'])) { final m = RegExp(r'(\d{1,2})[:\s](\d{2})').firstMatch(t); return ParsedCommand('alarm', value: m != null ? '${m.group(1)}:${m.group(2)}' : ''); }
    if (has(['اتصل', 'call'])) { final m = RegExp(r'(\+?\d[\d\s-]{5,})').firstMatch(t); return ParsedCommand('call', target: m?.group(1)?.replaceAll(RegExp(r'\s'), '') ?? ''); }
    if (has(['ابحث', 'بحث', 'جوجل', 'google'])) { final q = t.replaceAll(RegExp(r'ابحث عن|بحث عن|ابحث|افتح جوجل|جوجل'), '').trim(); return ParsedCommand('search', target: q, value: 'google'); }
    if (has(['يوتيوب', 'youtube'])) { final q = t.replaceAll(RegExp(r'افتح|ابحث عن|يوتيوب|youtube'), '').trim(); return ParsedCommand('search', target: q, value: 'youtube'); }
    if (has(['اضغط', 'دوس', 'click'])) { final m = RegExp(r'(?:على|علي|on)\s+(.+)').firstMatch(t); return ParsedCommand('click', target: m?.group(1)?.trim() ?? ''); }
    if (has(['اكتب', 'type'])) { final m = RegExp(r'(?:اكتب|type)\s+(?:لي|لي\s+)?["«]?(.+?)["»]?$').firstMatch(t); return ParsedCommand('type', target: m?.group(1)?.trim() ?? ''); }
    if (has(['افتح', 'ادخل', 'ادخللي', 'شغل', 'قوم', 'open'])) { final name = t.replaceAll(RegExp(r'افتح|ادخللي|ادخل|شغل|قوم|open'), '').replaceAll(RegExp(r'لي|يا|ال'), '').trim(); if (name.isNotEmpty) return ParsedCommand('open_app', target: name); }
    return null;
  }
}
