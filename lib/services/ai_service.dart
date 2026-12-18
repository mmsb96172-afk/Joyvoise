import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models.dart';
class AiService {
  static const _system = '''أنت مساعد صوتي يتحكم في هاتف أندرويد. سيصلك أمر صوتي (عربي/إنجليزي) وقائمة تطبيقات مثبتة. أرجع JSON فقط لا غير، بهذا الشكل: {"action":"...","target":"...","value":"..."} الخيارات: open_app, search, open_url, call, sms, alarm, flashlight, volume, settings, back, home, recents, click, type, chat. إذا كان الأمر سؤالاً أو محادثة عادية استخدم chat. لا تشرح، أرجع JSON فقط.''';
  Future<bool> hasKey() async { final s = await AppSettings.load(); return s['provider'] != 'off' && (s['apiKey'] ?? '').isNotEmpty; }
  Future<String?> ping() async { final s = await AppSettings.load(); if (s['provider'] == 'off' || (s['apiKey'] ?? '').isEmpty) return 'فعّل مزود وادخل مفتاح أول'; try { final c = await understand('افتح الواتساب', ['واتساب']); return c == null ? 'الموديل رجع رد غير مفهوم' : null; } catch (e) { return 'خطأ: $e'; } }
  Future<ParsedCommand?> understand(String command, List<String> apps) async {
    final s = await AppSettings.load();
    if (s['provider'] == 'off' || (s['apiKey'] ?? '').isEmpty) return null;
    try {
      final userMsg = 'الأمر: "$command"\nالتطبيقات المثبتة: ${apps.take(300).join(' | ')}';
      final raw = s['provider'] == 'gemini' ? await _gemini(s['apiKey']!, s['model']!, userMsg) : await _openRouter(s['apiKey']!, s['model']!, userMsg);
      final json = _extractJson(raw);
      if (json == null) return null;
      return ParsedCommand.fromJson(jsonDecode(json));
    } catch (_) { return null; }
  }
  Future<String> _gemini(String key, String model, String msg) async {
    final res = await http.post(Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$key'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'systemInstruction': {'parts': [{'text': _system}]}, 'contents': [{'role': 'user', 'parts': [{'text': msg}]}], 'generationConfig': {'temperature': 0.1, 'responseMimeType': 'application/json'}}));
    final j = jsonDecode(res.body);
    return j['candidates'][0]['content']['parts'][0]['text'] as String;
  }
  Future<String> _openRouter(String key, String model, String msg) async {
    final res = await http.post(Uri.parse('https://openrouter.ai/api/v1/chat/completions'), headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $key'}, body: jsonEncode({'model': model, 'messages': [{'role': 'system', 'content': _system}, {'role': 'user', 'content': msg}], 'temperature': 0.1}));
    final j = jsonDecode(res.body);
    return j['choices'][0]['message']['content'] as String;
  }
  String? _extractJson(String text) { final c = text.replaceAll('```json', '').replaceAll('```', '').trim(); final s = c.indexOf('{'); final e = c.lastIndexOf('}'); return (s >= 0 && e > s) ? c.substring(s, e + 1) : null; }
}
