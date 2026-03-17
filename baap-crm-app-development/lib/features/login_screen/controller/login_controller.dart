import 'dart:async';
import 'dart:developer';
import 'package:baap_crm_app/features/group/repo/group_repo.dart';
import 'package:baap_crm_app/utils/device_helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/auth_storage_helper.dart';
import '../../../utils/constants/app_strings/regex_strings.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/login_response_model.dart';
import '../model/check_member_model.dart';
import '../repo/login_repo.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find<LoginController>();
  final formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  final TextEditingController passTextEditingController =
      TextEditingController();

  final String emailValidationKey = "emailValidation";
  final String passValidationKey = "passValidation";
  final String emailPassVisibilityKey = "emailPassVisibility";
  static const String otpTimerKey = "otpTimerKey";

  bool isEmailValid = false;
  bool isPassValid = false;
  bool isPhoneValid = false;
  bool isOtpValid = false;
  bool autovalidateMode = false;
  bool isOtp = false;
  bool showLoginButton = false;
  bool isMobileLoginMode = false;

  Timer? _otpTimer;
  int remainingSeconds = 30;
  bool canResendOtp = false;

  final LoginRepo _loginRepo = LoginRepo();
  final NetworkService _service = getIt<NetworkService>();

  bool isEmail(String value) => RegexStrings.emailRegex.hasMatch(value);
  bool isPhone(String value) => RegexStrings.phoneRegex.hasMatch(value);

  // Switch to Mobile Login Mode
  void switchToMobileLogin() {
    isMobileLoginMode = true;
    isOtp = false;
    emailController.clear();
    phoneController.clear();
    passTextEditingController.clear();
    _otpTimer?.cancel();

    formKey.currentState?.reset();
    autovalidateMode = false;
    update();
  }

  void switchToEmailLogin() {
    isMobileLoginMode = false;
    isOtp = false;

    emailController.clear();
    passTextEditingController.clear();
    _otpTimer?.cancel();

    formKey.currentState?.reset();
    autovalidateMode = false;
    update();
  }

  // Send OTP and Show OTP Field (Called when arrow clicked)
  void sendOtpAndShowField() async {
    final input = phoneController.text.trim();
    if (input.length == 10 && isPhone(input)) {
      // First show the OTP field
      isOtp = true;
      update();
      update([passValidationKey, emailPassVisibilityKey]);

      // Then send OTP
      await sendOtp();
    } else {
      ToastServices.error(
          "Invalid Input", "Please enter valid 10-digit mobile number");
    }
  }

  // Submit Email and Password
  Future<void> submitEmailPassword() async {
    final isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) {
      autovalidateMode = true;
      update([emailValidationKey, passValidationKey, emailPassVisibilityKey]);
      return;
    }
    await loginEmailPassword();
  }

  Future<void> sendOtp() async {
    showLoadingDialog();
    try {
      Map<String, dynamic> data = {"phone": phoneController.text.trim()};
      await _loginRepo.sendOtp(data: data);
      // Clear OTP field
      passTextEditingController.clear();
      isPhoneValid = true;
      isOtpValid = false;

      startOtpTimer();
      ToastServices.success(
          "Success", "OTP sent successfully to ${phoneController.text}");
    } catch (e) {
      String errorMessage = e.toString().replaceFirst('Exception: ', '');
      ToastServices.error("Error", errorMessage);
      // Reset OTP mode on error
      isOtp = false;
      update([passValidationKey, emailPassVisibilityKey]);
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> verifyOtp() async {
    String? deviceId = await DeviceHelper().getDeviceId();
    showLoadingDialog();
    try {
      Map<String, dynamic> data = {
        "phone": phoneController.text.trim(),
        "otp": passTextEditingController.text.trim(),
        "device_id": deviceId ?? ""
      };
      final resp = await _service
          .postRequest(
        EndPoint.verifyOtpUrl,
        body: data,
        unauthorizedFallback: true,
      )
          .catchError((e) {
        LoggerService.log("Line90: $e");
      });

      if (resp != null) {
        final LoginResponse loginResponse = LoginResponse.fromJson(resp);
        AuthStorageHelper.saveTokenPreferences(loginResponse);

        // After successful login, check if single or multiple groups
        await _handlePostLoginFlow();

        phoneController.clear();
        passTextEditingController.clear();
        deviceId = null;
      } else {
        ToastServices.error("Error", "Invalid OTP. Please try again.");
      }
    } catch (e) {
      LoggerService.log("Error verifying OTP: $e");
      ToastServices.error("Error", "Invalid OTP. Please try again.");
    } finally {
      hideLoadingDialog();
    }
  }

  void startOtpTimer() {
    remainingSeconds = 30;
    canResendOtp = false;
    _otpTimer?.cancel();
    update([otpTimerKey]);

    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        update([otpTimerKey]);
      } else {
        canResendOtp = true;
        timer.cancel();
        update([otpTimerKey]);
      }
    });
  }

  loginEmailPassword() async {
    showLoadingDialog();
    try {
      String? deviceId = await DeviceHelper().getDeviceId();

      Map<String, dynamic> data = {
        "email": emailController.text.trim(),
        "password": passTextEditingController.text.trim(),
        "device_id": deviceId ?? ""
      };

      final resp = await _service
          .postRequest(EndPoint.authUrl, body: data, unauthorizedFallback: true)
          .catchError((e) {
        LoggerService.log("Line90: $e");
        return null; // Ensure we return null on error
      });

      if (resp != null &&
          resp is Map<String, dynamic> &&
          resp.containsKey("access_token")) {
        final LoginResponse loginResponse = LoginResponse.fromJson(resp);
        AuthStorageHelper.saveTokenPreferences(loginResponse);
        GetStorage().write(LocalStorageKeyStrings.isLogin, true);

        // After successful login, check if single or multiple groups
        await _handlePostLoginFlow();

        emailController.clear();
        passTextEditingController.clear();
        resetForm();
      } else {
        ToastServices.error(
            "Error", "Invalid email or password. Please try again.");
      }
    } on DioException catch (dioError) {
      final statusCode = dioError.response?.statusCode;
      final message = dioError.response?.data['message'] ?? "Unknown error";
      if (statusCode == 401) {
        ToastServices.error("Error", message);
      } else {
        ToastServices.error("Error", "Network error: ${dioError.message}");
      }
    } catch (err) {
      log("Error verifying email/password: $err");
      ToastServices.error("Error", "Something went wrong. Please try again.");
    } finally {
      hideLoadingDialog();
    }
  }

  // New method to handle post-login flow
  Future<void> _handlePostLoginFlow() async {
    try {
      // First get group data to check if single or multiple groups
      final userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      final groupData = await _getGroupDataCount(userId);

      if (groupData != null && groupData['count'] == 1) {
        // Single group - check member status without clientId
        LoggerService.log("Single group detected - checking member status");
        await _checkMemberStatusAndNavigate();
      } else if (groupData != null && groupData['count'] > 1) {
        // Multiple groups - navigate to group selection screen
        LoggerService.log(
            "Multiple groups detected - navigating to group screen");
        ToastServices.success("Success", "Login successful.");
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.group);
      } else {
        // No groups or error - navigate to group screen as fallback
        LoggerService.log(
            "No groups or error - navigating to group screen as fallback");
        ToastServices.success("Success", "Login successful.");
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.group);
      }
    } catch (e) {
      LoggerService.log("Error in post-login flow: $e");
      ToastServices.error(
          "Error", "Failed to complete login process. Please try again.");

      final storage = GetStorage();
      storage.remove(LocalStorageKeyStrings.accessToken);
      storage.remove(LocalStorageKeyStrings.refreshToken);
      storage.remove(LocalStorageKeyStrings.loggedInUserId);
      storage.remove(LocalStorageKeyStrings.isLogin);
    }
  }

  // Helper method to get group count using existing GroupRepo
  Future<Map<String, dynamic>?> _getGroupDataCount(String userId) async {
    try {
      final groupRepo = GroupRepo();
      final groupData = await groupRepo.getGroupData(userId: userId);

      final clientCount = groupData?.clients?.length ?? 0;
      LoggerService.log("Group count: $clientCount");

      return {
        'count': clientCount,
        'data': groupData,
        'clients': groupData?.clients ?? []
      };
    } catch (e) {
      LoggerService.log("Error getting group count: $e");
      return null;
    }
  }

  // Check member status for single group
  Future<void> _checkMemberStatusAndNavigate() async {
    try {
      showLoadingDialog();
      // Call without clientId for single group scenario
      final memberStatus = await _loginRepo.checkMemberStatus();

      if (memberStatus?.isActive == true) {
        ToastServices.success("Success", "Login successful.");
        LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.group);
      } else {
        ToastServices.error("Error", "User is not active");

        final storage = GetStorage();
        storage.remove(LocalStorageKeyStrings.accessToken);
        storage.remove(LocalStorageKeyStrings.refreshToken);
        storage.remove(LocalStorageKeyStrings.loggedInUserId);
        storage.remove(LocalStorageKeyStrings.isLogin);
      }
    } catch (e) {
      LoggerService.log("Error checking member status: $e");
      ToastServices.error(
          "Error", "Failed to verify user status. Please try again.");

      final storage = GetStorage();
      storage.remove(LocalStorageKeyStrings.accessToken);
      storage.remove(LocalStorageKeyStrings.refreshToken);
      storage.remove(LocalStorageKeyStrings.loggedInUserId);
      storage.remove(LocalStorageKeyStrings.isLogin);
    } finally {
      hideLoadingDialog();
    }
  }

  // Check Email and Password for Email Login Mode
  void checkEmailPassword() {
    final email = emailController.text.trim();
    final password = passTextEditingController.text.trim();

    isEmailValid = isValidEmail(email);
    isPassValid = isValidPassword(password);

    update([emailValidationKey, passValidationKey, emailPassVisibilityKey]);
  }

  // Check Mobile Number in Mobile Login Mode
  void checkMobileNumber() {
    final mobile = phoneController.text.trim();
    isPhoneValid = isValidPhone(mobile);

    update([emailValidationKey]);
  }

  // Check OTP
  void checkOtp() {
    final otp = passTextEditingController.text.trim();
    isOtpValid = otp.length == 6 && RegexStrings.otpRegex.hasMatch(otp);

    update([passValidationKey, emailPassVisibilityKey]);
  }

  bool isValidEmail(String email) =>
      email.trim().isNotEmpty && RegexStrings.emailRegex.hasMatch(email);

  bool isValidPassword(String password) =>
      password.trim().isNotEmpty && password.length >= 6;

  bool isValidPhone(String phone) =>
      phone.isNotEmpty &&
      RegexStrings.phoneRegex.hasMatch(phone) &&
      phone.length == 10;

  bool passwordVisibility = true;
  void togglePasswordVisibility() {
    passwordVisibility = !passwordVisibility;
    update([passValidationKey]);
  }

  // Method to resend OTP
  void resendOtp() {
    if (canResendOtp && isPhone(phoneController.text.trim())) {
      sendOtp();
    }
  }

  void resetForm() {
    phoneController.clear();
    emailController.clear();
    passTextEditingController.clear();
    isEmailValid = false;
    isPassValid = false;
    isPhoneValid = false;
    isOtpValid = false;
    autovalidateMode = false;
    isOtp = false;
    showLoginButton = false;
    isMobileLoginMode = false;
    _otpTimer?.cancel();
    update();
  }

  @override
  void onClose() {
    _otpTimer?.cancel();
    // emailController.dispose();
    // phoneController.dispose();
    // passTextEditingController.dispose();
    super.onClose();
  }
}
