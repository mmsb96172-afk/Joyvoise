import 'package:flutter/material.dart';
import '../config.dart';
import '../services/ai_service.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final _keyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  String _provider = 'gemini';
  bool _obscure = true;
  bool _testing = false;
  @override
  void initState() { super.initState(); AppSettings.load().then((s) { setState(() { _provider = s['provider']!; _keyCtrl.text = s['apiKey']!; _modelCtrl.text = s['model']!; }); }); }
  Future<void> _save() async { await AppSettings.save(provider: _provider, apiKey: _keyCtrl.text, model: _modelCtrl.text); if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('💾 تم الحفظ بنجاح ✅'))); }
  Future<void> _test() async { setState(() => _testing = true); await _save(); final err = await AiService().ping(); if (!mounted) return; setState(() => _testing = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: err == null ? Colors.green.shade700 : Colors.red.shade700, content: Text(err == null ? '🎉 الاتصال شغال تمام!' : '⚠️ $err'))); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.black, appBar: AppBar(backgroundColor: Colors.black, title: const Text('الإعدادات ⚙️', style: TextStyle(color: Colors.white))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('المزود (الموديل المجاني)', style: TextStyle(color: Colors.white70, fontSize: 14)), const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: _provider, dropdownColor: Colors.grey.shade900, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(border: OutlineInputBorder(), filled: true, fillColor: Colors.grey),
          items: const [DropdownMenuItem(value: 'gemini', child: Text('Gemini (مجاني من Google)')), DropdownMenuItem(value: 'openrouter', child: Text('OpenRouter (موديلات مجانية)')), DropdownMenuItem(value: 'off', child: Text('بدون AI (أوامر محلية فقط)'))],
          onChanged: (v) => setState(() => _provider = v ?? 'gemini')),
        const SizedBox(height: 18), const Text('API Key 🔑', style: TextStyle(color: Colors.white70, fontSize: 14)), const SizedBox(height: 8),
        TextField(controller: _keyCtrl, obscureText: _obscure, style: const TextStyle(color: Colors.white), decoration: InputDecoration(filled: true, fillColor: Colors.grey.shade900, border: const OutlineInputBorder(), hintText: 'الصق المفتاح هنا...', hintStyle: const TextStyle(color: Colors.grey), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off, color: Colors.grey), onPressed: () => setState(() => _obscure = !_obscure)))),
        const SizedBox(height: 6), const Text('Gemini: مفتاح مجاني من aistudio.google.com/apikey\nOpenRouter: مفتاح مجاني من openrouter.ai/keys', style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 18), const Text('اسم الموديل 🧠', style: TextStyle(color: Colors.white70, fontSize: 14)), const SizedBox(height: 8),
        TextField(controller: _modelCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(filled: true, fillColor: Colors.grey.shade900, border: OutlineInputBorder(), hintText: 'مثال: gemini-2.5-flash', hintStyle: TextStyle(color: Colors.grey))),
        const SizedBox(height: 24),
        ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: _testing ? null : _test, icon: _testing ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.wifi_tethering), label: const Text('اختبار الاتصال', style: TextStyle(color: Colors.white, fontSize: 16))),
        const SizedBox(height: 12),
        ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, padding: const EdgeInsets.symmetric(vertical: 14)), onPressed: _save, icon: const Icon(Icons.save), label: const Text('حفظ الإعدادات ✅', style: TextStyle(color: Colors.white, fontSize: 16))),
      ]),
    );
  }
}
