// // ignore_for_file: deprecated_member_use

// import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../utils/constants/app_colors.dart';
// import '../../utils/constants/app_images.dart';
// import '../../utils/logger_service.dart';
// import '../../utils/themes/app_text_style.dart';
// import '../../utils/widgets/backgourn_image_widget.dart';
// import '../../utils/widgets/buttons/primary_elevated_button.dart';
// import 'controller/bottom_nav_bar_controller.dart';

// class NoPermissionScreen extends StatelessWidget {
//   final String? title;
//   final String? message;
//   final String? featureName;
//   final IconData? icon;
//   final bool showContactAdmin;
//   final bool showBackButton;
//   final VoidCallback? onBackPressed;
//   final VoidCallback? onContactAdmin;

//   const NoPermissionScreen({
//     super.key,
//     this.title,
//     this.message,
//     this.featureName,
//     this.icon,
//     this.showContactAdmin = true,
//     this.showBackButton = true,
//     this.onBackPressed,
//     this.onContactAdmin,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
//     return Scaffold(
//       key: scaffoldKey,
//       body: _buildSafeContent(context, scaffoldKey),
//     );
//   }

//   Widget _buildSafeContent(
//       BuildContext context, GlobalKey<ScaffoldState> scaffoldKey) {
//     return GetBuilder<BottomNavBarController>(
//       init: BottomNavBarController(),
//       builder: (controller) {
//         if (controller == null) {
//           return _buildFallbackUI(context, scaffoldKey);
//         }
//         try {
//           return _buildMainContent(context, scaffoldKey, controller);
//         } catch (e) {
//           LoggerService.log("Error building main content: $e");
//           return _buildFallbackUI(context, scaffoldKey);
//         }
//       },
//     );
//   }

//   Widget _buildMainContent(BuildContext context,
//       GlobalKey<ScaffoldState> scaffoldKey, BottomNavBarController controller) {
//     final displayTitle = title ?? 'Access Denied';
//     final displayMessage = message ?? _getDefaultMessage(controller);
//     final displayIcon = icon ?? _getAppropriateIcon(controller);

//     return Stack(
//       children: [
//         Column(
//           children: [
//             const BackgroundImageWidget(
//               mobileHeightFactor: 0.25,
//               webHeight: 0.2,
//               imagePath: AppImages.crmImage,
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(20.0),
//                 child: Column(
//                   children: [
//                     Expanded(
//                       child: Center(
//                         child: SingleChildScrollView(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               _buildPermissionDeniedIllustration(
//                                   displayIcon, controller),
//                               40.height,
//                               Text(
//                                 displayTitle,
//                                 style: AppTextStyle.mediumHeader.copyWith(
//                                   fontSize: 28,
//                                   color: AppColors.white,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                                 textAlign: TextAlign.center,
//                               ),
//                               20.height,
//                               Container(
//                                 padding: const EdgeInsets.all(20),
//                                 decoration: BoxDecoration(
//                                   color: AppColors.black.withOpacity(0.7),
//                                   borderRadius: BorderRadius.circular(16),
//                                   border: Border.all(
//                                     color: AppColors.skyBlueBackgroundColor
//                                         .withOpacity(0.3),
//                                   ),
//                                 ),
//                                 child: Column(
//                                   children: [
//                                     Text(
//                                       displayMessage,
//                                       style: AppTextStyle.mediumNormalText
//                                           .copyWith(
//                                         fontSize: 16,
//                                         color: AppColors.white.withOpacity(0.9),
//                                         height: 1.5,
//                                       ),
//                                       textAlign: TextAlign.center,
//                                     ),
//                                     20.height,
//                                     _buildPermissionInfo(controller),
//                                   ],
//                                 ),
//                               ),
//                               40.height,
//                               _buildActionButtons(context, controller),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildFallbackUI(
//       BuildContext context, GlobalKey<ScaffoldState> scaffoldKey) {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, size: 80, color: AppColors.redColorDark),
//           SizedBox(height: 20),
//           Text("Something went wrong"),
//         ],
//       ),
//     );
//   }

//   String _getDefaultMessage(BottomNavBarController? controller) {
//     if (controller?.hasApiError == true) {
//       return 'Unable to connect to the server. Please check your internet connection and try again.';
//     }
//     return 'You don\'t have permission to access ${featureName ?? 'this feature'}. Please contact your administrator.';
//   }

//   IconData _getAppropriateIcon(BottomNavBarController? controller) {
//     if (controller?.hasApiError == true) return Icons.wifi_off_outlined;
//     return Icons.lock_outline;
//   }

//   Widget _buildPermissionDeniedIllustration(
//       IconData iconData, BottomNavBarController? controller) {
//     Color primaryColor = (controller?.hasApiError == true)
//         ? AppColors.textGreyColor
//         : AppColors.redColorDark;
//     return Icon(iconData, size: 100, color: primaryColor);
//   }

//   Widget _buildPermissionInfo(BottomNavBarController? controller) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (controller?.hasApiError == true)
//           const Text("Connection issue detected")
//         else
//           const Text("Contact your administrator for access"),
//       ],
//     );
//   }

//   Widget _buildActionButtons(
//       BuildContext context, BottomNavBarController? controller) {
//     return Column(
//       children: [
//         PrimaryElevatedButton(
//           label: (controller?.hasApiError == true) ? "Retry" : "Go Back",
//           onPressed: () {
//             if (controller?.hasApiError == true) {
//               controller?.fetchBottomNavData();
//             } else {
//               controller?.handleBackNavigation();
//               Navigator.of(context).pop();
//             }
//           },
//           buttonColor: AppColors.textGreyColor,
//         ),
//         20.height,
//         PrimaryElevatedButton(
//           label: "Return to Dashboard",
//           onPressed: () {
//             controller?.resetNavigationHistory();
//             controller?.updateBottomNavIndex(0);
//           },
//           buttonColor: AppColors.backgroundColor,
//         ),
//       ],
//     );
//   }
// }
