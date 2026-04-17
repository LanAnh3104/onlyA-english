// ignore_for_file: prefer_const_constructors, avoid_print

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:onlya_english/app/themes/theme.dart';
import 'app/middleware/auth/bindings/auth_binding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/modules/account/controllers/account_controller.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  
  // Load Theme Preference early
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;

  // Khởi tạo Firebase với cấu hình từ firebase_options.dart
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Cấu hình Firebase
  );


  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  // Initialize AccountController early for theme management
  final accountController = Get.put(AccountController(), permanent: true);
  
  runApp(MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  void initState() {
    super.initState();
    initialization();
  }

  void initialization() async {
    print('Pausing ...');
    await Future.delayed(const Duration(seconds: 1));
    print('unPausing');
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    final accountController = Get.find<AccountController>();

    return Obx(() => GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: accountController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
      title: 'OnlyA',
      initialRoute: AppRoutes.AUTH_CHECKER,
      initialBinding: AuthBinding(),
      getPages: AppPages.pages,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('en', 'US'),
        const Locale('vi', 'VN'),
      ],
    ));
  }
}
