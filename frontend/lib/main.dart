import 'package:flutter/material.dart';
import 'core/theme/system_colors.dart';
import 'package:frontend/presentation/screens/login_screens.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // theme cau hinh o day se ap dung cho TAT CA screen ben trong
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskQuest System',
      theme: ThemeData(
        scaffoldBackgroundColor: SystemColors.black,
        textTheme: GoogleFonts.robotoMonoTextTheme(
          Theme.of(context).textTheme,
        ).apply(
          bodyColor: SystemColors.white,
        ),
      ),
      // man hinh dau tien la Login, ben trong Login se check token de auto-login
      home: const LoginScreens(),
    );
  }
}