import 'package:flutter/services.dart';
class AccessibilityChannel {
  static const _ch = MethodChannel('joy/accessibility');
  Future<bool> isReady() async => await _ch.invokeMethod<bool>('isReady') ?? false;
  Future<bool> back() async => await _ch.invokeMethod<bool>('back') ?? false;
  Future<bool> home() async => await _ch.invokeMethod<bool>('home') ?? false;
  Future<bool> recents() async => await _ch.invokeMethod<bool>('recents') ?? false;
  Future<bool> clickText(String t) async => await _ch.invokeMethod<bool>('clickText', {'text': t}) ?? false;
  Future<bool> typeText(String t) async => await _ch.invokeMethod<bool>('typeText', {'text': t}) ?? false;
}
