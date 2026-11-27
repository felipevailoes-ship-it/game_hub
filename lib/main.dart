import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/game_list_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const ember = Color(0xFFC9A227);
    return GetMaterialApp(
      title: 'Game Souls',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: ember, brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF151515),
          foregroundColor: ember,
          centerTitle: true,
        ),
      ),
      home: const GameListPage(),
    );
  }
}