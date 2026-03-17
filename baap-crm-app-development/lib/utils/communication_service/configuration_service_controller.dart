import 'package:baap_crm_app/utils/communication_service/configuration_service_repo.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/notification_manager_class.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../features/lead/model/get_all_sms_template_modal.dart';
import '../../features/leads/controller/leads_controller.dart';
import '../logger_service.dart';
import '../themes/app_text_style.dart';
import '../widgets/bottomSheet/common_bottom_sheet.dart';
import 'communication_service.dart';
import 'select_sms_template_screen.dart';

class ConfigurationService extends GetxController {
  static final ConfigurationService _instance =
      ConfigurationService._internal();
  ConfigurationService._internal();
  factory ConfigurationService() => _instance;
  final GlobalKey<FormState> whatsAppFormKey = GlobalKey<FormState>();

  final _serviceRepo = ConfigurationServiceRepo();
  final _communicationService = CommunicationService();
  TextEditingController whatsAppMessageController = TextEditingController();

  final String textappAllKey = "textappAllKey";
  bool isLoading = false;
  Future<void> makeCall({
    required String phoneNumber,
    String? leadId,
  }) async {
    try {
      final formattedNumber = _formatPhoneNumber(phoneNumber);
      final payload = {
        "customerNumber": formattedNumber,
        "agentNumber": "+917499564364",
        // "+91${GetStorage().read(LocalStorageKeyStrings.loggedInUserNumber)}",
        "pilotNumber": "+917499564364",
        // "+91${GetStorage().read(LocalStorageKeyStrings.loggedInUserNumber)}",
        "recordingFlag": 1,
      };
      LoggerService.log("leadId $leadId");
      if (leadId != null) {
        payload["lead_id"] = leadId;
      }
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await _serviceRepo.clickToCall(payload: payload, clientId: clientId);
      if (response) {
        ToastServices.success("Success", "Call Sent Successfully!");
      } else {
        ToastServices.error("Service Busy", "Service is busy!");
      }
    } catch (e) {
      ToastServices.error("Error", "An Error Occurred!");
    }
  }

  String _formatPhoneNumber(String number) {
    final clean = number.replaceAll(RegExp(r'[^\d+]'), '');
    if (clean.length == 10) return '+91$clean';
    if (clean.length == 12 && clean.startsWith('91')) return '+$clean';
    if (clean.length == 13 && clean.startsWith('+91')) return clean;
    return number;
  }

  static Future<void> initiateCall(
      {required String phoneNumber, String? leadId}) async {
    final controller = ConfigurationService();
    final settings = NotificationSettingsManager().getAllSettings(
      storageKey: LocalStorageKeyStrings.notificationConfigurationSettingn,
    );
    LoggerService.log("setting $settings");
    if (settings.isCallEnabled) {
      controller.makeCall(
        leadId: leadId,
        phoneNumber: phoneNumber,
      );
    } else {
      await controller._communicationService.makePhoneCall(phoneNumber);
    }
  }

  void openWhatsAppMessageBottomSheet({
    String? leadId,
    String? mobileNumber,
    TextEditingController? whatsAppMsgController,
    required dynamic context,
  }) {
    CommonBottomSheet.show(
      isDismissible: true,
      enableDrag: true,
      body: DraggableScrollableSheet(
        initialChildSize: 0.70,
        minChildSize: 0.70,
        maxChildSize: 0.70,
        expand: false,
        builder: (context, scrollController) {
          return _whatsAppBottomSheet(
              leadId: leadId ?? "",
              mobileNumber: mobileNumber.toString(),
              whatsAppMsgController: whatsAppMsgController);
        },
      ),
    );
  }

  _whatsAppBottomSheet({
    required String leadId,
    required String mobileNumber,
    TextEditingController? whatsAppMsgController,
  }) {
    final controller = whatsAppMsgController ?? TextEditingController();

    return SafeArea(
      child: SizedBox(
        height: 350,
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Form(
            key: whatsAppFormKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Send WhatsApp Message",
                  style: AppTextStyle.mediumHeader.copyWith(fontSize: 18),
                ),
                20.height,
                TitleTextFormField(
                  title: "WhatsApp Message",
                  isStarTitleRequired: true,
                  hintText: "Enter Message",
                  maxLines: 4,
                  controller: controller,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter a message.";
                    }
                    return null;
                  },
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.skyBlueBackgroundColor),
                  ),
                ),
                const Spacer(),
                PrimaryElevatedButton(
                  label: "Send Message",
                  buttonColor: AppColors.skyBlueBackgroundColor,
                  onPressed: () {
                    if (whatsAppFormKey.currentState?.validate() ?? false) {
                      sendWhatsAppMessage(
                        message: controller.text.trim(),
                        leadId: leadId,
                        mobileNumber: mobileNumber,
                      );
                    }
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> sendWhatsAppMessage({
    required String message,
    required String leadId,
    required String mobileNumber,
  }) async {
    LoggerService.log("send number $mobileNumber");
    try {
      final settings = NotificationSettingsManager().getAllSettings(
        storageKey: LocalStorageKeyStrings.notificationConfigurationSettingn,
      );
      LoggerService.log("setting $settings");
      if (settings.isWhatsappEnabled) {
        agentWhatsAppMessage(
            leadId: leadId, message: message, mobileNumber: mobileNumber);
      } else {
        LoggerService.log("mobileNumber $mobileNumber");
        _communicationService.openWhatsAppChat(
            phoneNumber: mobileNumber, message: message);
      }
    } catch (e) {
      ToastServices.error(
        "Message Failed",
        "Unable to send WhatsApp message. Please try again or check your internet connection.",
      );
    } finally {
      whatsAppMessageController.clear();
    }
  }

  Future<void> agentWhatsAppMessage({
    required String leadId,
    required String message,
    String? mobileNumber,
  }) async {
    try {
      Map<String, dynamic> payload;
      if (mobileNumber.toString().trim().isNotEmpty &&
          leadId.toString().isEmpty) {
        final cleanedNumber = mobileNumber!.replaceAll(RegExp(r'\D'), '');
        final last10Digits = cleanedNumber.length >= 10
            ? cleanedNumber.substring(cleanedNumber.length - 10)
            : cleanedNumber;

        payload = {
          "phone_number": last10Digits,
          "message": message,
          "message_type": "whatsapp"
        };
      } else {
        payload = {
          "lead_ids": [leadId],
          "message": message,
          "message_type": "whatsapp"
        };
      }
      CommonBottomSheet.hideBottomSheet();
      final response =
          await _serviceRepo.clickToWhatsappMessage(payload: payload);

      if (response) {
        ToastServices.success("Send", "WhatsApp Message Sent successfully!");
      }
    } catch (e) {
      return;
    }
  }

  List<String> templateNames = [];
  String? selectedTemplate;
  String? selectedTemplateId;
  String smsLeadId = "";
  String smsMobileNumber = "";

  void openSmsBottomSheet({
    String? leadId,
    String? leadMobileNumber,
  }) {
    smsLeadId = leadId ?? "";
    smsMobileNumber = leadMobileNumber ?? "";
    CommonBottomSheet.show(
      isDismissible: true,
      enableDrag: true,
      body: DraggableScrollableSheet(
        initialChildSize: 0.80,
        minChildSize: 0.80,
        maxChildSize: 0.80,
        expand: false,
        builder: (context, scrollController) {
          return ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: Container(
              width: double.infinity,
              color: AppColors.white,
              child: _smsBottomSheet(),
            ),
          );
        },
      ),
    );
  }

  Widget _smsBottomSheet() {
    return const SelectSmsTemplate();
  }

  void selectMessageTemplate({required String value}) {
    selectedTemplate = value;
    selectedTemplateId = smsTemplatesMap[value];
    update(["template"]);
  }

  void sendSms() {
    if (selectedTemplateId == null) {
      ToastServices.error("Error", "Please select a template");
      return;
    }

    isLoading = true;
    update(["send_button"]);

    final LeadsController leadsController = Get.find<LeadsController>();
    Map<String, dynamic> payload;

    if (smsLeadId.isEmpty && smsMobileNumber.isNotEmpty) {
      payload = {
        "phone_number": smsMobileNumber,
        "message_type": "text",
        "template_id": selectedTemplateId,
      };
    } else if (smsLeadId.isNotEmpty || leadsController.leadIdList.isNotEmpty) {
      List<String> leadIds = leadsController.leadIdList.isNotEmpty
          ? leadsController.leadIdList
          : [smsLeadId];

      payload = {
        "lead_ids": leadIds,
        "message_type": "text",
        "template_id": selectedTemplateId,
      };
    } else {
      isLoading = false;
      update(["send_button"]);
      ToastServices.error("Error", "Data not found!");
      return;
    }

    sendAPISms(payload: payload);
    CommonBottomSheet.hideBottomSheet();
  }

  GetAllSmsTemplates? allSmsTemplatesResponse;
  Map<String, String> smsTemplatesMap = {};

  Future<void> getSMSNotificationTemplates() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await _serviceRepo.getAllSMSTemplates(clientId: clientId);

      if (response != null) {
        allSmsTemplatesResponse = response;
        templateNames.clear();
        smsTemplatesMap.clear();
        final List<Template> templates = response.templates ?? [];
        for (var template in templates) {
          final dynamic sms = template.smsTemplate;
          final String? smsText = sms is String ? sms : null;
          final String? id = template.id;
          if (smsText != null && smsText.isNotEmpty && id != null) {
            templateNames.add(smsText.trim());
            smsTemplatesMap[smsText.trim()] = id;
          }
        }
        update(["template"]);
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to load templates: $e");
    }
  }

  Future<void> sendAPISms({required Map<String, dynamic> payload}) async {
    final LeadsController leadsController = Get.find<LeadsController>();
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final bool response = await _serviceRepo.sendSmsNotification(
          clientId: clientId, payload: payload);

      if (response) {
        ToastServices.success("Success", "Message sent successfully!");
        // Reset selection after successful send
        selectedTemplate = null;
        selectedTemplateId = null;
        leadsController.leadIdList.clear();
        update(["template"]);
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to send message: $e");
    } finally {
      isLoading = false;
      update(["send_button"]);
    }
  }
}
