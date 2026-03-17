import 'dart:async';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/communication_service/sms_communication_servicie.dart';
import '../../../utils/logger_service.dart';
import '../controller/lead_controller.dart';

class CustomChatInput extends StatelessWidget {
  final TextEditingController controller;
  final String phoneNumber;
  final String leadId;
  final String statusId;

  const CustomChatInput(
      {super.key,
      required this.controller,
      required this.phoneNumber,
      required this.leadId,
      required this.statusId});

  @override
  Widget build(BuildContext context) {
    final LeadDetailController leadDetailController =
        Get.find<LeadDetailController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTextStyle.mediumNormalText.copyWith(fontSize: 20),
              decoration: InputDecoration(
                hintText: 'Type here to send message  . . .',
                hintStyle: AppTextStyle.hintStyle,
                border: InputBorder.none,
              ),
            ),
          ),
          10.width,
          GestureDetector(
            //dont remove these commented line
            // onTap: () => _handleAction('send', leadDetailController),
            onTap: () {
              ConfigurationService configurationService =
                  ConfigurationService();
              configurationService.openSmsBottomSheet(
                leadId: leadDetailController.activeLeadId,
                leadMobileNumber: leadDetailController.leadPhone,
              );
            },
            child: _iconButton(
              AppImages.coreSendIcon,
              AppColors.white,
              AppColors.skyBlueBackgroundColor,
              shadow: true,
            ),
          ),
          8.width,
          GestureDetector(
            onTap: () => _handleAction('call', leadDetailController),
            child: _iconButton(
              AppImages.callIcon,
              AppColors.white,
              AppColors.skyBlueBackgroundColor,
              shadow: true,
            ),
          ),
        ],
      ),
    );
  }

  void _handleAction(
      String actionType, LeadDetailController leadDetailController) async {
    final message = controller.text.trim();

    if (actionType == 'send' && message.isEmpty) {
      LoggerService.log("Cannot send empty message.");
      return;
    }

    final Map<String, dynamic> payload = {
      "lead_id": leadId,
      "assigned_to":
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      "status": statusId,
      "action_type": actionType == 'send' ? 'message' : 'call',
      "sub_action_type": 'outgoing',
      "lead_date": DateTime.now().toUtc().toIso8601String(),
      "message_content": message.isNotEmpty ? message : "Outgoing Call",
    };
    if (actionType == "send") {
      leadDetailController.createLeadLog(payload);
    }

    try {
      if (actionType == 'send') {
        final SmsService smsService = SmsService();
        final bool result = await smsService.sendSms(
          to: phoneNumber,
          message: message,
        );
        if (result) {
          controller.clear();
          ToastServices.success("Message Sent", "Message sent successfully!");
        }
      } else if (actionType == 'call') {
        ConfigurationService.initiateCall(
            phoneNumber: phoneNumber, leadId: leadId);
        Timer(
          const Duration(milliseconds: 500),
          () {
            leadDetailController.getAllLogsItem();
          },
        );
      }
    } catch (e) {
      LoggerService.log("❌ Error in _handleAction: $e");
    }
  }

  Widget _iconButton(String assetPath, Color bgColor, Color iconColor,
      {bool shadow = false}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: shadow
            ? [
                const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: Center(
        child: SvgPicture.asset(
          assetPath,
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          width: 20,
          height: 20,
        ),
      ),
    );
  }
}