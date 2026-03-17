import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';

class TextAll extends StatefulWidget {
  const TextAll({super.key});

  @override
  State<TextAll> createState() => _TextAllState();
}

class _TextAllState extends State<TextAll> {
  final ConfigurationService configurationService =
      Get.put(ConfigurationService());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      configurationService.selectedTemplate = null;
      configurationService.selectedTemplateId = null;
      configurationService.getSMSNotificationTemplates();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  "Send SMS Message",
                  style: AppTextStyle.largeNormalText
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                5.height,
                Text(
                  "Select a template to send message",
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.textGreyColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                20.height,
                _buildTemplateSection(),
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
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SafeArea(child: _buildActionButtons()),
        ),
      ],
    );
  }

  Widget _buildTemplateSection() {
    return GetBuilder<ConfigurationService>(
      id: "template",
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select SMS Template",
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontWeight: FontWeight.w600),
            ),
            10.height,
            if (controller.templateNames.isEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Text("Loading templates...")),
              ),
            ] else ...[
              Container(
                constraints: const BoxConstraints(maxHeight: 300),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: controller.templateNames.length,
                  itemBuilder: (context, index) {
                    final template = controller.templateNames[index];
                    final isSelected = controller.selectedTemplate == template;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? AppColors.skyBlueBackgroundColor
                              : Colors.grey.shade300,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected
                            ? AppColors.skyBlueBackgroundColor.withOpacity(0.1)
                            : Colors.white,
                      ),
                      child: RadioListTile<String>(
                        value: template,
                        groupValue: controller.selectedTemplate,
                        onChanged: (String? value) {
                          if (value != null) {
                            controller.selectMessageTemplate(value: value);
                          }
                        },
                        title: Text(
                          template,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: isSelected
                                ? AppColors.skyBlueBackgroundColor
                                : Colors.black87,
                            fontWeight:
                                isSelected ? FontWeight.w500 : FontWeight.w400,
                          ),
                        ),
                        activeColor: AppColors.skyBlueBackgroundColor,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        dense: true,
                        visualDensity: VisualDensity.compact,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return GetBuilder<ConfigurationService>(
      id: "send_button",
      builder: (controller) {
        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: controller.selectedTemplate != null
                        ? AppColors.skyBlueBackgroundColor
                        : Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    elevation: 2,
                  ),
                  onPressed: (controller.isLoading ||
                          controller.selectedTemplate == null)
                      ? null
                      : () => controller.sendSms(),
                  icon: controller.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white, size: 18),
                  label: Text(
                    controller.isLoading ? "Sending..." : "Send Message",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            12.width,
            Expanded(
              child: SizedBox(
                height: 50,
                child: PrimaryOutlinedButton(
                  label: "Cancel",
                  fontSize: 15,
                  prefixIcon: Icons.close,
                  iconSize: 18,
                  onPressed: () {
                    controller.selectedTemplate = null;
                    controller.selectedTemplateId = null;
                    controller.update(["template"]);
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
}
