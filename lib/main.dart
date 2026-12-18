import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
void main() => runApp(const JoyVoiceApp());
class JoyVoiceApp extends StatelessWidget {
  const JoyVoiceApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Joy Voice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
