import 'package:flutter/material.dart';
import 'progress_service.dart';
import 'screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressService.init();
  runApp(const MemoryApp());
}

class MemoryApp extends StatelessWidget {
  const MemoryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Game',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const StartScreen(),
        '/levels': (context) => const LevelSelectionScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
