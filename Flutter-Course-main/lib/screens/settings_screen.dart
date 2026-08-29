import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';
import '../widgets/custom_font.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Enhancement 2: Signs the user out, clears the saved session, and returns to Login.
  Future<void> _signOut(BuildContext context) async {
    await UserService().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LogInScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: FB_DARK_PRIMARY,
        foregroundColor: FB_TEXT_COLOR_WHITE,
        title: CustomFont(
          text: 'Settings',
          fontSize: ScreenUtil().setSp(22),
          color: FB_TEXT_COLOR_WHITE,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: ListenableBuilder(
        listenable: themeProvider,
        builder: (context, child) {
          return ListView(
            children: [
              SwitchListTile(
                title: CustomFont(
                  text: 'Dark mode',
                  fontSize: ScreenUtil().setSp(16),
                  color: Theme.of(context).textTheme.bodyLarge?.color ??
                      Colors.black,
                ),
                subtitle: CustomFont(
                  text: 'Save your theme preference on this device',
                  fontSize: ScreenUtil().setSp(12),
                  color: Colors.grey,
                ),
                value: themeProvider.isDarkMode,
                activeThumbColor: FB_PRIMARY,
                onChanged: (value) => themeProvider.toggleTheme(value),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: CustomFont(
                  text: 'Sign Out',
                  fontSize: ScreenUtil().setSp(16),
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
                onTap: () => _signOut(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
