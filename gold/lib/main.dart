import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/network/api_service.dart';
import 'core/storage/storage_manager.dart';
import 'routes/routes.dart';
import 'routes/routes_name.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize StorageManager
  await Get.putAsync(() => StorageManager().init(), permanent: true);
  
  // Initialize ApiService
  Get.put(ApiService(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'LuxeLoom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBackground,
        primaryColor: AppColors.lightPrimary,
        colorScheme: const ColorScheme.light(
          primary: AppColors.lightPrimary,
          secondary: AppColors.lightAccent,
          background: AppColors.lightBackground,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBackground,
        primaryColor: AppColors.darkPrimary,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.darkPrimary,
          secondary: AppColors.darkAccent,
          background: AppColors.darkBackground,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system, 
      initialRoute: RoutesName.splash,
      getPages: Routes.routes,
      builder: (context, widget) {
        return SafeArea(
          bottom: true,
          left: false,
          right: false,
          top: false,
          child: SizedBox.expand(child: widget));
      },
    );
  }
}
