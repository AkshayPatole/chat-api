import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/communication_service/configuration_service_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/instance_manager.dart';

import '../constants/app_colors.dart';

class SelectSmsTemplate extends StatelessWidget {
  const SelectSmsTemplate({super.key});

  @override
  Widget build(BuildContext context) {
    ConfigurationService configurationService = Get.put(ConfigurationService());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      configurationService.selectedTemplate = null;
      configurationService.selectedTemplateId = null;
      configurationService.getSMSNotificationTemplates();
      configurationService.update(["template"]);
    });
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: GetBuilder<ConfigurationService>(
          id: "template",
          builder: (controller) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: configurationService.templateNames.isEmpty
                ? Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select SMS Template',
                          style: AppTextStyle.largeHeader.copyWith(
                            color: AppColors.skyBlueBackgroundColor,
                          ),
                        ),
                        30.height,
                        const DataNotFoundWidget(),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select SMS Template',
                        style: AppTextStyle.largeHeader.copyWith(
                          color: AppColors.skyBlueBackgroundColor,
                        ),
                      ),
                      20.height,
                      Expanded(
                        child: ListView.builder(
                          itemCount: configurationService.templateNames.length,
                          itemBuilder: (context, index) {
                            final template =
                                configurationService.templateNames[index];
                            return _TemplateItem(
                              template: template,
                              isSelected:
                                  configurationService.selectedTemplate ==
                                      template,
                              onTap: () {
                                configurationService.selectMessageTemplate(
                                    value: template);
                              },
                            );
                          },
                        ),
                      ),
                      20.height,
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              configurationService.selectedTemplate != null
                                  ? configurationService.sendSms
                                  : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.skyBlueBackgroundColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Send',
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _TemplateItem extends StatelessWidget {
  final String template;
  final bool isSelected;
  final VoidCallback onTap;

  const _TemplateItem({
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected
              ? AppColors.skyBlueBackgroundColor.withOpacity(0.2)
              : Colors.grey.shade300,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
        color: isSelected
            ? AppColors.skyBlueBackgroundColor.withOpacity(0.1)
            : Colors.white,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isSelected
                  ? Icon(
                      Icons.check_circle,
                      color: AppColors.skyBlueBackgroundColor,
                      size: 24,
                    )
                  : Icon(
                      Icons.radio_button_unchecked,
                      color: Colors.grey.shade400,
                      size: 24,
                    ),
              16.width,
              Expanded(
                child: Text(
                  template,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
