import 'package:flutter/material.dart';
import 'package:android_intent_plus/android_intent.dart';
import '../services/ai_service.dart';
import '../services/intent_executor.dart';
import '../services/local_nlu.dart';
import '../services/voice_service.dart';
import 'settings_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final voice = VoiceService();
  final ai = AiService();
  final executor = IntentExecutor();
  bool listening = false;
  bool a11yOn = false;
  bool hasKey = false;
  final List<Map<String, String>> log = [];
  @override
  void initState() { super.initState(); _boot(); }
  Future<void> _boot() async { await voice.init(); await executor.apps.refresh(); final on = await executor.a11y.isReady(); final key = await ai.hasKey(); if (mounted) setState(() { a11yOn = on; hasKey = key; }); }
  Future<void> _onMic() async {
    if (listening) return;
    setState(() => listening = true);
    try {
      final text = await voice.listenOnce(locale: 'ar');
      if (text.isEmpty) { _addLog('🎤', 'ما سمعت شي'); return; }
      _addLog('🗣️', text);
      var cmd = await ai.understand(text, executor.apps.appNames);
      cmd ??= LocalNlu.parse(text);
      if (cmd == null) { _respond('ما فهمت الأمر، جرب تقول: افتح الواتساب'); return; }
      _respond(await executor.execute(cmd));
    } finally { if (mounted) setState(() => listening = false); }
  }
  void _respond(String text) { _addLog('🤖', text); voice.speak(text); }
  void _addLog(String icon, String text) { setState(() => log.insert(0, {'icon': icon, 'text': text})); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: const Text('Joy Voice 🎙️', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(tooltip: 'الإعدادات', icon: const Icon(Icons.settings, color: Colors.white70), onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); _boot(); }),
          IconButton(tooltip: 'تفعيل خدمة الوصول', icon: Icon(a11yOn ? Icons.accessibility_new : Icons.accessibility, color: a11yOn ? Colors.greenAccent : Colors.redAccent), onPressed: () => AndroidIntent(action: 'android.settings.ACCESSIBILITY_SETTINGS').launch()),
        ],
      ),
      body: Column(children: [
        if (!hasKey) MaterialBanner(backgroundColor: Colors.orange.shade900, content: const Text('⚠️ ما أدخلت API key بعد — التطبيق شغال بالأوامر المحلية. دوس الترس فوق لإدخال المفتاح المجاني', style: TextStyle(color: Colors.white, fontSize: 12)), actions: [TextButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); _boot(); }, child: const Text('افتح الإعدادات'))]),
        if (!a11yOn) Container(width: double.infinity, color: Colors.red.shade900, padding: const EdgeInsets.all(10), child: const Text('⚠️ فعّل خدمة الوصول (Joy Voice) من الإعدادات عشان التطبيق يضغط ويكتب من غير ما تلمس', style: TextStyle(color: Colors.white, fontSize: 12))),
        Expanded(child: log.isEmpty ? const Center(child: Text('جرّب تقول:\n"افتح الواتساب" — "ابحث عن كورة" — "ولّع الكشاف" — "منبه 6:30" — "اكتب مبروك"', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 15))) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: log.length, itemBuilder: (_, i) => Card(color: Colors.grey.shade900, child: ListTile(leading: Text(log[i]['icon']!, style: const TextStyle(fontSize: 22)), title: Text(log[i]['text']!, style: const TextStyle(color: Colors.white)))))),
        Padding(padding: const EdgeInsets.only(bottom: 30), child: GestureDetector(onTap: _onMic, child: AnimatedContainer(duration: const Duration(milliseconds: 250), width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: listening ? [Colors.redAccent, Colors.pinkAccent] : [Colors.blueAccent, Colors.cyan]), boxShadow: [BoxShadow(color: (listening ? Colors.red : Colors.blue).withOpacity(0.5), blurRadius: 30)]), child: Icon(listening ? Icons.graphic_eq : Icons.mic, size: 48, color: Colors.white)))),
        Text(listening ? 'أسامعك... اتكلم 🎤' : 'دوس الميكروفون وقول أمرك', style: const TextStyle(color: Colors.grey)),
      ]),
    );
  }
}
