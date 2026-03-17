// import 'dart:async';
// import 'package:baap_crm_app/features/home/controller/home_controller.dart';
// import 'package:get/get.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:phone_state/phone_state.dart';

// import '../logger_service.dart';


// class PhoneService {
//   static final PhoneService _instance = PhoneService._internal();

//   factory PhoneService() => _instance;

//   PhoneService._internal();

//   StreamSubscription<PhoneState>? _subscription;

//   HomeController get _homeController => Get.find<HomeController>();

//   static Future<void> init() async {
//     await _instance._initializePhoneStateListener();
//   }

//   Future<bool> _requestPermission() async {
//     final status = await Permission.phone.request();
//     return switch (status) {
//       PermissionStatus.granted || PermissionStatus.provisional => true,
//       _ => false,
//     };
//   }

//   Future<void> _initializePhoneStateListener() async {
//     final granted = await _requestPermission();

//     if (!granted) {
//       LoggerService.log('📵 Phone permission not granted.');
//       return;
//     }

//     LoggerService.log('📞 Phone permission granted. Starting phone state stream.');

//     _subscription = PhoneState.stream.listen((PhoneState state) async {
//       final status = state.status;
//       final number = state.number ?? 'Unknown';
//       final duration = state.duration?.toString() ?? 'Unknown';

//       LoggerService.log('[CALL STATUS] => ${status.name}');
//       LoggerService.log('[CALL NUMBER] => $number');
//       LoggerService.log('[CALL DURATION] => $duration');

//       if (status == PhoneStateStatus.CALL_ENDED ||
//           status == PhoneStateStatus.CALL_INCOMING ||
//           status == PhoneStateStatus.CALL_STARTED) {
//         try {
//           LoggerService.log('🔁 Triggering HomeController data reload...');
//            _homeController.initializeTimeWindow();
//             await _homeController.fetchCallLogs();
//               _homeController.loadInitialData();
//         } catch (e) {
//           LoggerService.log('❌ Error loading home data: $e');
//         }
//       }
//     });
//   }

//   void dispose() {
//     _subscription?.cancel();
//   }
// }
