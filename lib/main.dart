import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/main_screen.dart';
import 'services/visit_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await VisitService.init();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const SanpaiMusubiApp());
}

class SanpaiMusubiApp extends StatelessWidget {
  const SanpaiMusubiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '参拝むすび',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFAD1457)),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}
