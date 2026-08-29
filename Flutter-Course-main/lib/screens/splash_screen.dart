import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../services/user_service.dart';
import '../widgets/custom_font.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  // Enhancement 1: Shows splash briefly, then routes to Home if a session exists, otherwise Login.
  Future<void> _bootstrap() async {
    await Future.delayed(const Duration(seconds: 2));

    final isLoggedIn = await _userService.isLoggedIn();
    final user = await _userService.getSavedUser();

    if (!mounted) return;

    if (isLoggedIn && user != null) {
      final name = user.fullName.isNotEmpty ? user.fullName : user.username;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(username: name)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LogInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FB_DARK_PRIMARY,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomFont(
              text: 'yourspace',
              fontSize: ScreenUtil().setSp(40),
              color: FB_TEXT_COLOR_WHITE,
              fontFamily: 'VarelaRound',
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: ScreenUtil().setHeight(20)),
            const CircularProgressIndicator(color: FB_LIGHT_PRIMARY),
          ],
        ),
      ),
    );
  }
}
