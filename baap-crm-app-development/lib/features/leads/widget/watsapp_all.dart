import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/notification_manager_class.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/leads_controller.dart';

class WhatsappAll extends StatefulWidget {
  const WhatsappAll({super.key});

  @override
  State<WhatsappAll> createState() => _WhatsappAllState();
}

class _WhatsappAllState extends State<WhatsappAll> {
  final TextEditingController whatsappMessageController =
      TextEditingController();
  String? validationError;

  @override
  Widget build(BuildContext context) {
    final LeadsController leadsController = Get.find<LeadsController>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Create WhatsApp Message",
                  style: AppTextStyle.largeNormalText
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                5.height,
                Text(
                  "You can give name and select or add WhatsApp Message to send",
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.textGreyColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                20.height,
                TextField(
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 18,
                  ),
                  controller: whatsappMessageController,
                  maxLines: 5,
                  onChanged: (value) {
                    if (validationError != null) {
                      setState(() {
                        validationError = null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter WhatsApp Message',
                    hintStyle: AppTextStyle.mediumHeader
                        .copyWith(color: AppColors.lightGrey),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.skyBlueBackgroundColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.skyBlueBackgroundColor,
                      ),
                    ),
                  ),
                ),
                if (validationError != null) ...[
                  5.height,
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      validationError!,
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.redColorDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
                20.height,
              ],
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 10,
            bottom: MediaQuery.of(context).viewInsets.bottom +
                20, // Keyboard padding
          ),
          child: SafeArea(
            child: _scheduleButton(
                context, whatsappMessageController, leadsController),
          ),
        ),
      ],
    );
  }

  Widget _scheduleButton(
      BuildContext context,
      TextEditingController messageController,
      LeadsController leadsController) {
    return GetBuilder<LeadsController>(
      id: leadsController.whatsappAllKey,
      builder: (controller) {
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.skyBlueBackgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    elevation: 2,
                  ),
                  onPressed: (controller.isLoading)
                      ? null
                      : () async {
                          String messageText = messageController.text.trim();
                          if (messageText.isEmpty ||
                              messageText
                                  .replaceAll(RegExp(r'\s+'), '')
                                  .isEmpty) {
                            setState(() {
                              validationError = "Please Enter message";
                            });
                            return;
                          }
                          setState(() {
                            validationError = null;
                          });
                          CommonBottomSheet.hideBottomSheet();
                          final settings =
                              NotificationSettingsManager().getAllSettings(
                            storageKey: LocalStorageKeyStrings
                                .notificationConfigurationSettingn,
                          );
                          if (settings.isWhatsappEnabled) {
                            controller.campaignMessageController.text =
                                messageText;
                            await controller.sendWhatsappMessage();
                          } else {
                            ToastServices.warning("Not Available",
                                "Bulk message is not available!");
                          }
                        },
                  icon: (controller.isLoading)
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white, size: 16),
                  label: Text(
                    (controller.isLoading) ? "Sending..." : "Send",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            10.width,
            Expanded(
              child: SizedBox(
                height: 50,
                child: PrimaryOutlinedButton(
                  label: "Cancel",
                  fontSize: 15,
                  prefixIcon: Icons.close_outlined,
                  iconSize: 17,
                  onPressed: () {
                    // Clear field when cancelling
                    messageController.clear();
                    setState(() {
                      validationError = null;
                    });
                    CommonBottomSheet.hideBottomSheet();
                  },
                  textColor: AppColors.skyBlueBackgroundColor,
                  borderColor: AppColors.skyBlueBackgroundColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    whatsappMessageController.dispose();
    super.dispose();
  }
}