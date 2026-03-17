import 'package:baap_crm_app/features/home/controller/notification_controller.dart';
import 'package:baap_crm_app/firebase_options.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/services/network_connectivity_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
// import 'package:ola_maps/ola_maps.dart';

import '../features/profile/controller/theme_controller.dart';
import '../utils/constants/app_colors.dart';
import '../utils/dependency_locator.dart';
import '../utils/navigation/route_manager.dart';
import '../utils/services/action_notification_service.dart';
import '../utils/services/local_notification_service.dart';
import 'environment_config.dart';

class AppLoader {
  void loadApp(String path) async {
    await dotEnv.load(fileName: path);
    await GetStorage.init();
    WidgetsFlutterBinding.ensureInitialized();
    await _preInit();
    
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize Local Notification Service
    await LocalNotificationService.instance.initialize();

    // Initialize Action Notification Service
    await ActionNotificationService.instance.initialize();

    // Firebase Setup Above
    // Set the background message handler for FCM
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Flutter local notification
    Get.put(NotificationController());

    // Initialize Ola Maps instead of MapMyIndia
    // _initializeOlaMaps();
    
    runApp(const MyApp());
  }
}

// Replace MapMyIndia initialization with Ola Maps
// Future<void> _initializeOlaMaps() async {
//   try {
//     // Initialize Ola Maps with your API key
//     // Get your API key from: https://maps.olakrutrim.com/
//     // Olamaps.instance.initialize('YpKH2rZBOWhsEex4Iy0ATvGkHFgELpNG8Upv6xdM');

//     LoggerService.log('Ola Maps initialized successfully');
//   } catch (e) {
//     LoggerService.log('Error initializing Ola Maps: $e');
//   }
// }

Future<void> _preInit() async {
  initDependencyLocator();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppColors.transparent,
  ));
  await getIt.allReady();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());
    NetworkConnectivityService networkConnectivityService =
        NetworkConnectivityService();

    WidgetsBinding.instance.addPersistentFrameCallback(
      (timeStamp) {
        networkConnectivityService.initialize(context);
      },
    );

    return GetBuilder<ThemeController>(
        id: themeController.themeId,
        builder: (_) {
          return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.0)),
                  child: child!,
                );
              },
              theme: ThemeData(
                colorScheme:
                    ColorScheme.fromSeed(seedColor: AppColors.primaryColor),
                useMaterial3: true,
                splashColor: AppColors.transparent,
                highlightColor: AppColors.transparent,
                bottomNavigationBarTheme:
                    const BottomNavigationBarThemeData(elevation: 8.0),
                bottomSheetTheme: const BottomSheetThemeData(
                  surfaceTintColor: AppColors.white,
                  backgroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26.0),
                    ),
                  ),
                ),
              ),
              routerDelegate: AppRouter.router.routerDelegate,
              routeInformationParser: AppRouter.router.routeInformationParser,
              routeInformationProvider:
                  AppRouter.router.routeInformationProvider);
        });
  }
}