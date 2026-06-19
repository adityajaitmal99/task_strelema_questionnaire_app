import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'routes/app_pages.dart';
import 'services/storage_service.dart';
import 'services/location_service.dart';
import 'services/sync_service.dart';
import 'controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services before running the app
  await initServices();
  
  runApp(const MyApp());
}

Future<void> initServices() async {
  // Local cache (Hive + SharedPreferences)
  await Get.putAsync(() => StorageService().init());
  
  // Core utility services
  Get.put(LocationService());
  Get.put(SyncService());
  
  // Global Authentication Controller (persists across screens)
  Get.put(AuthController(), permanent: true);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Strelema Questionnaire',
      debugShowCheckedModeBanner: false,
      
      // Default theme settings styled with Indigo & Teal accents
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF131324),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF6C63FF),
          secondary: const Color(0xFF00C9A7),
          surface: const Color(0xFF1E1E2F),
          error: Colors.redAccent,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white.withValues(alpha: 0.9),
        ),
        
        // Custom widget themes for uniform design
        cardTheme: CardTheme(
          color: const Color(0xFF1E1E2F),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E2F),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: const Color(0xFF6C63FF),
          inactiveTrackColor: Colors.grey[800],
          thumbColor: const Color(0xFF6C63FF),
          overlayColor: const Color(0xFF6C63FF).withValues(alpha: 0.2),
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const Color(0xFF6C63FF);
            return Colors.grey;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const Color(0xFF6C63FF).withValues(alpha: 0.5);
            return Colors.grey[800];
          }),
        ),
      ),
      
      // Routing configuration
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
    );
  }
}
