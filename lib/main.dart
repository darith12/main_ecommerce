import 'package:final_ecommerce/views/home_screen.dart';
import 'package:final_ecommerce/views/mainview.dart';
import 'package:final_ecommerce/views/signup.dart';
import 'package:final_ecommerce/views/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WelcomeScreen(),
    );
  }
}
