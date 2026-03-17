
import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:baap_crm_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';

class WhatsappCampaign extends StatefulWidget {
  final LeadsController controller;
  const WhatsappCampaign({super.key, required this.controller});

  @override
  State<WhatsappCampaign> createState() => _WhatsappCampaignState();
}

class _WhatsappCampaignState extends State<WhatsappCampaign> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState> _datePickerKey = GlobalKey<FormFieldState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Content section
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Create Campaign",
                    style: AppTextStyle.largeNormalText
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  5.height,
                  Text(
                    "You can give name and select type of campaign!",
                    style: AppTextStyle.hintStyle.copyWith(
                      color: AppColors.textGreyColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  20.height,
                  // Campaign Name Field with Validation
                  _titleText(title: "Campaign Name", isTitleRequired: true),
                  TextFormField(
                    style: AppTextStyle.mediumNormalText
                        .copyWith(fontWeight: FontWeight.w400, fontSize: 15),
                    controller: widget.controller.campaignNameController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    inputFormatters: [
                       FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z\s]')),
                      TextInputFormatter.withFunction(
                        (oldValue, newValue) {
                          final newText =
                              newValue.text.replaceAll(RegExp(r'\s{2,}'), ' ');
                          return newValue.copyWith(
                            text: newText,
                            selection:
                                TextSelection.collapsed(offset: newText.length),
                          );
                        },
                      ),
                    ],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Campaign name is required';
                      }
                      if (value.trim().length < 3) {
                        return 'Campaign name must be at least 3 characters';
                      }
                      if (value.trim().length > 50) {
                        return 'Campaign name must be less than 50 characters';
                      }

                      if (!RegExp(r'^[a-zA-Z0-9\s\-_]+$')
                          .hasMatch(value.trim())) {
                        return 'Campaign name can only contain letters, numbers, spaces, hyphens, and underscores';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Campaign Name',
                      hintStyle: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.lightGrey,
                          fontWeight: FontWeight.w800),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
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
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                    ),
                  ),
                  20.height,
                  GetBuilder<LeadsController>(
                    id: widget.controller.selecteCampaignKey,
                    builder: (controller) => TitleDropdownWidget(
                      title: "Select Campaign Type",
                      textStyle: AppTextStyle.mediumHeader.copyWith(),
                      isTitleRequired: true,
                      items: controller.campaignTypes,
                      selectedValue: controller.selectedCampaignType,
                      onChanged: (value) {
                        controller.selectCampaign(
                            value: value.toString().trim());
                      },
                       decoration: InputDecoration(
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
            borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
                    ),
                  ),
                  15.height,
                  GetBuilder<LeadsController>(
                    id: widget.controller.templatesKey,
                    builder: (controller) => Column(
                      children: [
                        if (controller.selectedCampaignType.toLowerCase() ==
                            "text") ...[
                          _titleText(
                              title: "Select  Template", isTitleRequired: true),
                          10.height,
                          if (controller.templateNames.isEmpty) ...[
                            Text(
                              "No Templates Available!",
                              style: AppTextStyle.largeNormalText.copyWith(),
                            )
                          ],
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.templateNames.length,
                            itemBuilder: (context, index) {
                              final template = controller.templateNames[index];
                              return _TemplateItem(
                                template: template,
                                isSelected:
                                    controller.selectedTemplate == template,
                                onTap: () {
                                  controller.selectMessageTemplate(
                                    value: template,
                                  );
                                },
                              );
                            },
                          ),
                          10.height,
                        ],
                        if (controller.selectedCampaignType.toLowerCase() ==
                                "whatsapp" ||
                            controller.selectedCampaignType.toLowerCase() ==
                                "robo call") ...[
                          _titleText(
                              title: "Campaign Message", isTitleRequired: true),
                          TextFormField(
                            style: AppTextStyle.mediumNormalText
                                .copyWith(fontSize: 15),
                            controller:
                                widget.controller.campaignMessageController,
                            maxLines: 7,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Message is required';
                              }
                              if (value.trim().length < 10) {
                                return 'Message must be at least 10 characters';
                              }
                              if (value.trim().length > 1000) {
                                return 'Message must be less than 1000 characters';
                              }
                              // Check for inappropriate content (basic check)
                              List<String> forbiddenWords = [
                                'spam',
                                'scam',
                                'fraud'
                              ];
                              String lowerCaseValue = value.toLowerCase();
                              for (String word in forbiddenWords) {
                                if (lowerCaseValue.contains(word)) {
                                  return 'Message contains inappropriate content';
                                }
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Message (minimum 10 characters)',
                              hintStyle: AppTextStyle.mediumNormalText
                                  .copyWith(color: AppColors.lightGrey),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: AppColors.skyBlueBackgroundColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: AppColors.skyBlueBackgroundColor),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),

                  20.height,
                  GetBuilder<LeadsController>(
                    id: widget.controller.selecteMemberKey,
                    builder: (controller) => TitleDropdownWidget(
                      title: "Assign To",
                      textStyle: AppTextStyle.mediumHeader.copyWith(),
                      isTitleRequired: true,
                      items: controller.membersList,
                      selectedValue: controller.selectedMember,
                      onChanged: (value) {
                        controller.selectMember(value: value.toString());
                      },
                       decoration: InputDecoration(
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
            borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
                    ),
                  ),
                  15.height,
                  _immediateRadio(),
                  15.height,
                  GetBuilder<LeadsController>(
                    id: Get.find<LeadsController>().radioKey,
                    builder: (controller) {
                      if (controller.selectedRadioValue == "2") {
                        return Column(
                          children: [
                            _titleText(
                                title: "Schedule Date", isTitleRequired: true),
                            _buildDateTimePickerWithValidation(context),
                            15.height,
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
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
            child: SafeArea(
              child: SizedBox(
                height: 50,
                child: _scheduleButton(
                  context,
                  widget.controller.campaignNameController,
                  widget.controller.campaignMessageController,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _immediateRadio() {
    final LeadsController controller = Get.find<LeadsController>();
    return GetBuilder<LeadsController>(
      id: controller.radioKey,
      builder: (controller) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Radio<String>(
              value: "1",
              groupValue: controller.selectedRadioValue,
              onChanged: (value) {
                controller.selectRadioOption(value!);
                if (value == "1") {
                  setState(() {});
                  _datePickerKey.currentState?.reset();
                }
              },
              activeColor: AppColors.skyBlueBackgroundColor,
              fillColor:
                  WidgetStatePropertyAll(AppColors.skyBlueBackgroundColor),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Text(
              "Immediate",
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            20.width,
            Radio<String>(
              value: "2",
              groupValue: controller.selectedRadioValue,
              onChanged: (value) => controller.selectRadioOption(value!),
              activeColor: AppColors.skyBlueBackgroundColor,
              fillColor:
                  WidgetStatePropertyAll(AppColors.skyBlueBackgroundColor),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Text(
              "Schedule",
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateTimePickerWithValidation(BuildContext context) {
    final LeadsController controller = Get.find<LeadsController>();
    return GetBuilder<LeadsController>(
      id: controller.followUpKey,
      builder: (controller) => FormField<DateTime>(
        key: _datePickerKey,
        validator: (value) {
          if (controller.selectedRadioValue == "2") {
            if (controller.selectedDateTime == null) {
              return 'Please select schedule date and time';
            }
            DateTime now = DateTime.now();
            DateTime selectedDate = controller.selectedDateTime!;

            if (selectedDate.isBefore(now)) {
              return 'Schedule date cannot be in the past';
            }
            DateTime oneYearFromNow = now.add(const Duration(days: 365));
            if (selectedDate.isAfter(oneYearFromNow)) {
              return 'Schedule date cannot be more than 1 year from now';
            }
          }
          return null;
        },
        builder: (FormFieldState<DateTime> state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {
                  controller.showDateTimePicker(context);
                  state.didChange(controller.selectedDateTime);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: state.hasError ? Colors.grey.shade300 : Colors.grey.shade300,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        controller.selectedDateTime != null
                            ? controller.getFormattedDateTime()
                            : 'Schedule date & time',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: controller.selectedDateTime != null
                              ? AppColors.black
                              : AppColors.textGreyColor,
                        ),
                      ),
                      Icon(
                        Icons.calendar_month,
                        color: state.hasError
                            ? AppColors.skyBlueBackgroundColor
                            : AppColors.skyBlueBackgroundColor,
                      ),
                    ],
                  ),
                ),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 5),
                  child: Text(
                    state.errorText!,
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _scheduleButton(
    BuildContext context,
    TextEditingController textController,
    TextEditingController messageController,
  ) {
    final LeadsController controller = Get.find<LeadsController>();

    return GetBuilder<LeadsController>(
      id: controller.radioKey,
      builder: (controller) {
        String buttonText =
            controller.selectedRadioValue == "1" ? "Send" : "Schedule";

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
                  onPressed: () {
                    bool isValid = _validateForm(controller);

                    if (isValid) {
                      controller.createCampaign();
                    }
                  },
                  icon: const Icon(
                    Icons.send,
                    color: AppColors.white,
                    size: 17,
                  ),
                  label: Text(
                    buttonText,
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
                    _resetForm(controller, textController, messageController);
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

  bool _validateForm(LeadsController controller) {
    bool isFormValid = _formKey.currentState!.validate();
    String campaignName = controller.campaignNameController.text.trim();

    if (campaignName.isEmpty) {
      _showErrorSnackbar("Campaign name is required");
      return false;
    }

    // Validate based on campaign type
    if (controller.selectedCampaignType.toLowerCase() == "text") {
      if (controller.selectedTemplateId.isEmpty) {
        _showErrorSnackbar("Please select a template");
        return false;
      }
    } else if (controller.selectedCampaignType.toLowerCase() == "whatsapp" ||
        controller.selectedCampaignType.toLowerCase() == "robo call") {
      String message = controller.campaignMessageController.text.trim();
      if (message.isEmpty) {
        _showErrorSnackbar("Message is required");
        return false;
      }
    }

    if (controller.selectedMemberId.isEmpty) {
      _showErrorSnackbar("Please select a team member");
      return false;
    }

    if (controller.selectedRadioValue.isEmpty) {
      _showErrorSnackbar("Please select send option (Immediate or Schedule)");
      return false;
    }

    if (controller.selectedRadioValue == "2" &&
        controller.selectedDateTime == null) {
      _showErrorSnackbar("Please select schedule date and time");
      return false;
    }
    return isFormValid;
  }

  void _resetForm(
      LeadsController controller,
      TextEditingController textController,
      TextEditingController messageController) {
    textController.clear();
    messageController.clear();

    controller.selectedRadioValue = "1"; // Reset to immediate

    controller.selectedDateTime = null;

    setState(() {});
    _formKey.currentState?.reset();
    _datePickerKey.currentState?.reset();
    controller.update([controller.radioKey]);
    CommonBottomSheet.hideBottomSheet();
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      "Validation Error",
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade800,
      icon: const Icon(Icons.error_outline, color: Colors.red),
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(10),
      borderRadius: 8,
    );
  }

  Widget _titleText({bool isTitleRequired = false, required String title}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isTitleRequired) ...[
          Text(
            "*",
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.redColorDark,
            ),
          ),
          5.width,
        ],
        Text(
          title,
          style: AppTextStyle.mediumHeader,
        ),
        30.height,
      ],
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