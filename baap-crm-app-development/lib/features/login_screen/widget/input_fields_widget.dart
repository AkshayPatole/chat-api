
// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/constants/app_strings/validator_error_msg.dart';
import '../../../utils/constants/app_strings/regex_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/text_form_fields/custom_text_formfield_widget.dart';
import '../controller/login_controller.dart';

class InputFieldsWidget extends StatelessWidget {
  const InputFieldsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController loginController = Get.find<LoginController>();

    return GetBuilder<LoginController>(
      builder: (controller) {
        return Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Show Email/Password fields OR Mobile Number field based on login mode
              if (!controller.isMobileLoginMode) ...[
                // Email Input Field
                Text(
                  AppStrings.emailOrNumberText,
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.black,
                  ),
                ),
                GetBuilder<LoginController>(
                  id: loginController.emailValidationKey,
                  builder: (controller) {
                    return CustomTextField(
                      key: const ValueKey('email_field'), // Important: Add key for proper rebuild
                      hintText: "Enter Email",
                      hintTextColor: AppColors.textGreyColor,
                      controller: controller.emailController,
                      keyboardType: TextInputType.visiblePassword,                
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-z0-9@._+-]')),
                        LengthLimitingTextInputFormatter(100),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter valid  email ";
                        }
                        if (!controller.isEmail(value)) {
                          return ValidatorErrorMsg.invalidEmailAndPhone;
                        }
                        return null;
                      },
                      autovalidateMode: controller.autovalidateMode
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      onChanged: (value) {
                        controller.checkEmailPassword();
                      },
                    );
                  },
                ),

                20.height,

                // Password Input Field
                Text(
                  AppStrings.passwordOrOtpText,
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.black,
                  ),
                ),
                GetBuilder<LoginController>(
                  id: loginController.passValidationKey,
                  builder: (controller) {
                    return CustomTextField(
                      key: const ValueKey('password_field'), 
                      suffixIcon: InkWell(
                        onTap: () {
                          controller.togglePasswordVisibility();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SvgPicture.asset(
                            controller.passwordVisibility
                                ? AppImages.hideEyeIcon
                                : AppImages.eyeIcon,
                            color: AppColors.skyBlueBackgroundColor,
                          ),
                        ),
                      ),
                      isPassword: controller.passwordVisibility,
                      hintTextColor: AppColors.textGreyColor,
                      hintText: "Enter Password",
                      keyboardType: TextInputType.visiblePassword,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      controller: controller.passTextEditingController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter password";
                        }
                        if (value.length < 6) {
                          return ValidatorErrorMsg.passwordCountValidator;
                        }
                        return null;
                      },
                      autovalidateMode: controller.autovalidateMode
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      onChanged: (value) {
                        controller.checkEmailPassword();
                      },
                    );
                  },
                ),

                const SizedBox(height: 25),

                // Email Login Button
                GetBuilder<LoginController>(
                  id: loginController.emailPassVisibilityKey,
                  builder: (controller) {
                    return PrimaryElevatedButton(
                      buttonColor: AppColors.skyBlueBackgroundColor,
                      onPressed: () {
                        controller.submitEmailPassword();
                      },
                      label: AppStrings.loginText,
                      textColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 13),
                    );
                  },
                ),
              ],

              // Mobile Login Mode
              if (controller.isMobileLoginMode) ...[
                // Mobile Number Input Field
                Text(
                  "Mobile Number",
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.black,
                  ),
                ),
                GetBuilder<LoginController>(
                  id: loginController.emailValidationKey,
                  builder: (controller) {
                    return CustomTextField(
                      key: const ValueKey('mobile_field'),
                      hintText: "Enter Mobile Number",
                      hintTextColor: AppColors.textGreyColor,
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter mobile number';
                        } else if (!RegExp(r'^[6-9][0-9]{9}$')
                            .hasMatch(value)) {
                          return 'Enter valid mobile number';
                        } else if (RegExp(r'^(.)\1{9}$').hasMatch(value)) {
                          return 'Mobile number cannot have all same digits';
                        }
                        return null;
                      },
                      autovalidateMode: controller.autovalidateMode
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      onChanged: (value) {
                        controller.checkMobileNumber();
                      },
                      suffixIcon: controller.phoneController.text.length == 10
                          ? Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                onTap: () async {
                              FocusScope.of(context).unfocus();
                                  await Future.delayed(
                                      const Duration(milliseconds: 100));
                                  controller.sendOtpAndShowField();
                                },
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 24,
                                ),
                              ),
                            )
                          : null,
                    );
                  },
                ),

                20.height,

                // OTP Input Field (Show only after arrow click)
                if (controller.isOtp) ...[
                  Text(
                    "OTP",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.black,
                    ),
                  ),
                  GetBuilder<LoginController>(
                    id: loginController.passValidationKey,
                    builder: (controller) {
                      return CustomTextField(
                        key: const ValueKey('otp_field'), 
                        hintTextColor: AppColors.textGreyColor,
                        hintText: "Enter 6-digit OTP",
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        controller: controller.passTextEditingController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter OTP";
                          }
                          if (value.length != 6 ||
                              !RegexStrings.otpRegex.hasMatch(value)) {
                            return ValidatorErrorMsg.invalidOtp;
                          }
                          return null;
                        },
                        autovalidateMode: controller.autovalidateMode
                            ? AutovalidateMode.always
                            : AutovalidateMode.disabled,
                        onChanged: (value) {
                          controller.checkOtp();
                        },
                      );
                    },
                  ),

                  // OTP Timer Display
                  GetBuilder<LoginController>(
                    id: LoginController.otpTimerKey,
                    builder: (controller) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (!controller.canResendOtp)
                              Text(
                                "Resend OTP in ${controller.remainingSeconds}s",
                                style: AppTextStyle.hintStyle.copyWith(
                                  color: AppColors.labelTextColor,
                                  fontSize: 12,
                                ),
                              ),
                            if (controller.canResendOtp)
                              InkWell(
                                onTap: () {
                                  controller.resendOtp();
                                },
                                child: Text(
                                  "Resend OTP",
                                  style: AppTextStyle.hintStyle.copyWith(
                                    color: AppColors.skyBlueBackgroundColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 25),

                  // Verify OTP Button
                  GetBuilder<LoginController>(
                    id: loginController.emailPassVisibilityKey,
                    builder: (controller) {
                      return PrimaryElevatedButton(
                        buttonColor: AppColors.skyBlueBackgroundColor,
                        onPressed: () {
                          controller.verifyOtp();
                        },
                        label: "Verify OTP",
                        textColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 13),
                      );
                    },
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
