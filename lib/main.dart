import 'package:flutter/material.dart';

import 'splash_screen/view/splash_screen.dart';
import 'utils/AppColor.dart';
import 'utils/AppFont.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BillReel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColor.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColor.primary,
          primary: AppColor.primary,
          surface: AppColor.background,
          error: AppColor.danger,
        ),
        textTheme: AppFont.textTheme(context),
        dividerColor: AppColor.line,
      ),
      home: const SplashScreen(),
    );
  }
}
