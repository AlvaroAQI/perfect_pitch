import 'package:flutter/material.dart';
import 'view/login_view.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Ingreso', home: LoginScreen());
  }
}
