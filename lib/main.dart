
import 'package:flutter/material.dart';
import 'go_plus_screen.dart';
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
       '/screen21': (context) => const Screen21(),
        '/screen20': (context) => const Screen20(),
        '/screen19': (context) => const Screen19(),
        '/screen5': (context) => const Screen5(),
        '/go_plus_screen': (context) => const GoPlusScreen(),
        '/main_home_screen': (context) => const MainHomeScreen(),
        
      },
    );
  }
}
