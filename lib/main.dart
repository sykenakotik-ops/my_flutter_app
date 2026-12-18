
import 'package:flutter/material.dart';
import 'main_home_screen.dart';


void main() {
  runApp(const ForexITP());
}

class ForexITP extends StatelessWidget {
  const ForexITP({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ForexITP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      initialRoute: '/main_home_screen',
      routes: {
       '/main_home_screen': (context) =>  MainHomeScreen(),
      },
    );
  }
}
