import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../controller/profile_controller.dart';

class NotificationBottomSheetWidget extends StatefulWidget {
  final String title;
  final String subtitle;

  const NotificationBottomSheetWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  State<NotificationBottomSheetWidget> createState() =>
      _NotificationBottomSheetWidgetState();
}

class _NotificationBottomSheetWidgetState
    extends State<NotificationBottomSheetWidget> {
  late final TextEditingController textController;
  late final GlobalKey<FormState> formKey;
  late final FocusNode textFocusNode;

  @override
  void initState() {
    super.initState();
    textController = TextEditingController();
    formKey = GlobalKey<FormState>();
    textFocusNode = FocusNode();
  }

  @override
  void dispose() {
    textController.dispose();
    textFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();

    String callType = "";
    if (widget.title.contains("Missed")) {
      callType = "missed";
    } else if (widget.title.contains("Incoming")) {
      callType = "incoming";
    } else if (widget.title.contains("Outgoing")) {
      callType = "outgoing";
    }

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          GetBuilder<ProfileController>(
                            id: profileController.loadingKey,
                            builder: (controller) {
                              return GestureDetector(
                                onTap: controller.isLoading
                                    ? null
                                    : () => CommonBottomSheet.hideBottomSheet(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: controller.isLoading
                                        ? Colors.grey.shade300
                                        : AppColors.skyBlueBackgroundColor
                                            .withOpacity(
                                                0.2), // Added color here
                                    borderRadius: BorderRadius.circular(8),
                                  ), 
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: SvgPicture.asset(
                                      AppImages.skyArrowDownWordIcon,
                                      color: controller.isLoading
                                          ? AppColors.skyBlueBackgroundColor
                                          : AppColors
                                              .skyBlueBackgroundColor, // Made consistent
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          16.width,
                          Text(
                            widget.title,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      26.height,
                      Text(
                        widget.subtitle,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GetBuilder<ProfileController>(
                        id: profileController.selectMessageKey,
                        builder: (controller) {
                          return GetBuilder<ProfileController>(
                            id: profileController.loadingKey,
                            builder: (loadingController) {
                              return TitleDropdownWidget(
                                hintText: "Select Message Type",
                                items: controller.messageOptions,
                                autovalidateMode: AutovalidateMode.disabled,
                                selectedValue: controller.messageSelectedValue,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Please select a message type";
                                  }
                                  return null;
                                },
                                onChanged: loadingController.isLoading
                                    ? null
                                    : (value) {
                                        controller
                                            .selectMessage(value.toString());
                                      },
                                         border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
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
                                  borderSide:
                                      const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: Colors.red),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      15.height,
                      GetBuilder<ProfileController>(
                        id: profileController.loadingKey,
                        builder: (controller) {
                          return TextFormField(
                            controller: textController,
                            focusNode: textFocusNode,
                            enabled: !controller.isLoading,
                            maxLines: 7,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter a message";
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              hintText: 'Enter your message here...',
                              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                 color:AppColors.skyBlueBackgroundColor,
                                  width: 1,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              errorStyle: AppTextStyle.mediumHeader.copyWith(
                                color: Colors.red.shade700,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                      20.height,
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Colors.grey, width: 0.5),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: GetBuilder<ProfileController>(
                    id: profileController.loadingKey,
                    builder: (controller) {
                      return ElevatedButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () async {
                                // Unfocus to hide keyboard before validation
                                textFocusNode.unfocus();

                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                try {
                                  controller.setLoading(true);
                                  profileController.create(
                                    callType,
                                    profileController.messageSelectedValue,
                                    textController.text.trim(),
                                  );

                                  textController.clear();
                                  CommonBottomSheet.hideBottomSheet();
                                } catch (e) {
                                  CommonBottomSheet.hideBottomSheet();
                                  ToastServices.error("Error",
                                      "Failed to save notification template. Please try again.");
                                } finally {
                                  controller.setLoading(false);
                                }
                              },
                        icon: controller.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Icon(Icons.save_outlined,
                                color: Colors.white),
                        label: Text(
                          controller.isLoading ? 'Saving...' : 'Save',
                          style: AppTextStyle.mediumNormalText
                              .copyWith(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: controller.isLoading
                              ? Colors.grey.shade400
                              : AppColors.skyBlueBackgroundColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          minimumSize: const Size(double.infinity, 50),
                          elevation: controller.isLoading ? 0 : 2,
                        ),
                      );
                    },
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
