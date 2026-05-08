import 'package:flutter/material.dart';
import 'package:technical_test/core/di/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const HomecenterApp());
}

class HomecenterApp extends StatelessWidget {
  const HomecenterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homecenter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Homecenter App'),
        ),
      ),
    );
  }
}
