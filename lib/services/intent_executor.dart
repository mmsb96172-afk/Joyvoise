import 'package:android_intent_plus/android_intent.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:torch_light/torch_light.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volume_controller/volume_controller.dart';
import '../models.dart';
import 'accessibility_channel.dart';
import 'apps_service.dart';
class IntentExecutor {
  final apps = AppsService();
  final a11y = AccessibilityChannel();
  Future<String> execute(ParsedCommand c) async {
    switch (c.action) {
      case 'open_app': final ok = await apps.launch(c.target); return ok ? 'تمام، فتحت ${c.target}' : 'ما لقيت تطبيق باسم ${c.target}';
      case 'search': final q = Uri.encodeComponent(c.target); final url = c.value == 'youtube' ? 'https://www.youtube.com/results?search_query=$q' : 'https://www.google.com/search?q=$q'; await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication); return 'بحثت عن ${c.target}';
      case 'open_url': await launchUrl(Uri.parse(c.target), mode: LaunchMode.externalApplication); return 'فتحت الرابط';
      case 'call': if (c.target.isEmpty) return 'ما لقيت رقم'; await launchUrl(Uri.parse('tel:${c.target}')); return 'بتصل بـ ${c.target}';
      case 'sms': await launchUrl(Uri.parse('sms:${c.target}?body=${Uri.encodeComponent(c.value)}')); return 'فتحت رسالة لـ ${c.target}';
      case 'alarm': final parts = c.value.split(':'); await AndroidIntent(action: 'android.intent.action.SET_ALARM', arguments: {'android.intent.extra.alarm.HOUR': int.tryParse(parts[0]) ?? 7, 'android.intent.extra.alarm.MINUTES': parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0, 'android.intent.extra.alarm.SKIP_UI': false}).launch(); return 'ضبطت المنبه';
      case 'flashlight': final p = await Permission.camera.request(); if (!p.isGranted) return 'أعطني صلاحية الكاميرا عشان الكشاف'; if (c.value == 'off') { await TorchLight.disableTorch(); } else { await TorchLight.enableTorch(); } return c.value == 'off' ? 'طفيّت الكشاف' : 'ولّيت الكشاف';
      case 'volume': final v = await VolumeController.instance.getVolume(); if (c.value == 'mute') { await VolumeController.instance.setVolume(0); return 'كتمت الصوت'; } if (c.value == 'up') { await VolumeController.instance.setVolume((v + 0.1).clamp(0, 1)); return 'وسّعت الصوت'; } if (c.value == 'down') { await VolumeController.instance.setVolume((v - 0.1).clamp(0, 1)); return 'وطّيت الصوت'; } final pct = int.tryParse(c.value); if (pct != null) { await VolumeController.instance.setVolume(pct / 100); return 'صوتك على $pct%'; } return 'ما فهمت قيمة الصوت';
      case 'settings': const map = {'wifi': 'android.settings.WIFI_SETTINGS', 'bluetooth': 'android.settings.BLUETOOTH_SETTINGS', 'battery': 'android.settings.BATTERY_SAVER_SETTINGS', 'display': 'android.settings.DISPLAY_SETTINGS', 'apps': 'android.settings.APPLICATION_SETTINGS', 'sound': 'android.settings.SOUND_SETTINGS'}; await AndroidIntent(action: map[c.value] ?? 'android.settings.SETTINGS').launch(); return 'فتحت الإعدادات';
      case 'back': return await a11y.isReady() ? (await a11y.back() ? 'رجعت' : 'فعّل خدمة الوصول أول') : 'فعّل خدمة الوصول عشان أقدر أرجع';
      case 'home': return await a11y.home() ? 'روحت للرئيسية' : 'فعّل خدمة الوصول';
      case 'recents': return await a11y.recents() ? 'فتحت التطبيقات الأخيرة' : 'فعّل خدمة الوصول';
      case 'click': return await a11y.clickText(c.target) ? 'ضغطت على ${c.target}' : 'ما لقيت زر باسم ${c.target} أو خدمة الوصول مقفولة';
      case 'type': return await a11y.typeText(c.target) ? 'كتبت: ${c.target}' : 'افتح خانة كتابة أول أو فعّل خدمة الوصول';
      case 'chat': case 'say': return c.target.isNotEmpty ? c.target : 'حاضر';
      default: return 'ما فهمت الأمر';
    }
  }
}
