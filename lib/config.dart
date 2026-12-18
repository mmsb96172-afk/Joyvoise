import 'package:shared_preferences/shared_preferences.dart';
class AppSettings {
  static const _kProvider = 'ai_provider';
  static const _kKey = 'ai_key';
  static const _kModel = 'ai_model';
  static Future<Map<String, String>> load() async {
    final p = await SharedPreferences.getInstance();
    return {
      'provider': p.getString(_kProvider) ?? 'gemini',
      'apiKey': p.getString(_kKey) ?? '',
      'model': p.getString(_kModel) ?? 'gemini-2.5-flash',
    };
  }
  static Future<void> save({required String provider, required String apiKey, required String model}) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kProvider, provider);
    await p.setString(_kKey, apiKey.trim());
    await p.setString(_kModel, model.trim());
  }
}
