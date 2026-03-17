import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/login_controller.dart';
import '../widget/input_fields_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _topSectionAnimation;
  late Animation<Offset> _bottomSectionAnimation;
  late Animation<double> _formOpacityAnimation;
  static const platform = MethodChannel('com.yourapp/call_log');

  // Remove global controller declaration and use proper initialization
  LoginController get loginController {
    if (Get.isRegistered<LoginController>()) {
      return Get.find<LoginController>();
    } else {
      return Get.put(LoginController(), permanent: true);
    }
  }

  ThemeController get themeController {
    if (Get.isRegistered<ThemeController>()) {
      return Get.find<ThemeController>();
    } else {
      return Get.put(ThemeController());
    }
  }

  @override
  void initState() {
    super.initState();
    loginController;
    themeController;
    _requestPermissions();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _topSectionAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -0.2),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    ));

    _bottomSectionAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, 0.5),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    ));

    _formOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
    ));
    Future.delayed(const Duration(milliseconds: 300), () {
      _animationController.forward();
    });
  }

  Future<bool> _requestPermissions() async {
    try {
      return await platform.invokeMethod('requestPermissions') ?? false;
    } catch (e) {
      LoggerService.log("Error requesting permissions: $e");
      return false;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      left: false,
      right: false,
      child: Scaffold(
        body: Padding(
          padding:
              const EdgeInsets.only(right: 20, left: 20, top: 40, bottom: 40),
          child: Column(
            children: [
              20.height,
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      15.height,
                      SlideTransition(
                        position: _topSectionAnimation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SvgPicture.asset(AppImages.groupImage),
                            20.height,
                            Image.asset(
                              AppImages.crmImage,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            15.height,
                            Text(
                              AppStrings.crmText,
                              style: AppTextStyle.mediumHeader
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                            5.height,
                            const Divider(
                              color: AppColors.loginButtonColor,
                              thickness: 2,
                            ),
                          ],
                        ),
                      ),
                      30.height,
                      FadeTransition(
                        opacity: _formOpacityAnimation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GetBuilder<LoginController>(
                              init:
                                  loginController, // Ensure controller is initialized
                              builder: (controller) {
                                return Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () {
                                            FocusScope.of(context).unfocus();
                                            Future.delayed(
                                                const Duration(
                                                    milliseconds: 100), () {
                                              if (controller
                                                  .isMobileLoginMode) {
                                                controller.switchToEmailLogin();
                                              } else {
                                                controller
                                                    .switchToMobileLogin();
                                              }
                                            });
                                          },
                                          child: Text(
                                            controller.isMobileLoginMode
                                                ? "Login with Email"
                                                : "Login with Mobile Number",
                                            style:
                                                AppTextStyle.hintStyle.copyWith(
                                              color: AppColors
                                                  .skyBlueBackgroundColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    15.height,
                                    const InputFieldsWidget(),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SlideTransition(
                position: _bottomSectionAnimation,
                child: Column(
                  children: [
                    Image.asset(AppImages.baapCompanyImage),
                    20.height,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
