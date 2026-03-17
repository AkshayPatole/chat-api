// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/bottom_nav_bar/bottom_nav_bar.dart';
import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/features/leads/widget/watsapp_all.dart';
import 'package:baap_crm_app/features/leads/widget/whatsapp_campaign.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/communication_service/select_sms_template_screen.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../../lead/controller/lead_controller.dart';
import '../../profile/controller/theme_controller.dart';

class CreateCampaignTab extends StatelessWidget {
  const CreateCampaignTab({super.key});

  @override
  Widget build(BuildContext context) {
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();
    final LeadsController leadsController = Get.find<LeadsController>();
    final BottomNavBarController bottomNavController =
        BottomNavBarController.to();
    return GetBuilder<LeadsController>(
        id: leadsController.checkBoxKey,
        builder: (controller) {
          if (controller.isAnyItemSelected) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: GetBuilder<ThemeController>(
                  id: themeController.themeId,
                  builder: (themeCtrl) {
                    return Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.skyBlueBackgroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            elevation: 2,
                          ),
                          onPressed: () {
                            if (leadsController.isAnyItemSelected) {
                              _whatsappAllSheet(controller: leadsController);
                            } else {
                              ToastServices.message("Select CheckBox",
                                  "Please select at least one contact");
                            }
                          },
                          icon: SvgPicture.asset(
                            AppImages.whatAppColorIcon,
                            color: AppColors.white,
                          ),
                          label: Text(
                            "WhatsApp",
                            style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                                fontSize: 15),
                          ),
                        ),
                        12.width,
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.skyBlueBackgroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            elevation: 2,
                          ),
                          onPressed: () {
                            if (leadsController.isAnyItemSelected) {
                              _textCampaignSheet(controller: leadsController);
                            } else {
                              ToastServices.message("Select CheckBox",
                                  "Please select at least one contact");
                            }
                          },
                          icon: const Icon(
                            Icons.messenger_outline_sharp,
                            color: AppColors.white,
                          ),
                          label: Text(
                            "Text",
                            style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                                fontSize: 15),
                          ),
                        ),
                        12.width,
                        if (bottomNavController.hasPermission(
                            'CMP', 'create_campaign')) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.skyBlueBackgroundColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              elevation: 2,
                            ),
                            onPressed: () {
                              if (leadsController.isAnyItemSelected) {
                                _campaignSheet(controller: leadsController);
                              } else {
                                ToastServices.message("Select CheckBox",
                                    "Please select at least one contact");
                              }
                            },
                            icon: const Icon(
                              Icons.video_camera_front_outlined,
                              color: AppColors.white,
                            ),
                            label: Text(
                              "Campaign",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
            );
          } else {
            return const BottomNavBar();
          }
        });
  }

  // Clear all selected values and form data
  void _clearAllSelectedData(LeadsController controller) {
    controller.campaignNameController.clear();
    controller.campaignMessageController.clear();
    controller.selectedRadioValue = "1";
    controller.selectedDateTime = null;
    controller.clearAllSelections();
    controller.isCheck = false;

    // Clear selected template for text campaign
    controller.selectedTemplate = "";
    controller.selectedTemplateId = "";

    controller.update([
      controller.radioKey,
      controller.checkBoxKey,
      controller.templatesKey,
    ]);
  }

  _campaignSheet({required LeadsController controller}) {
    controller.getAllSmsTemplates();
    return CommonBottomSheet.show(
      isDismissible: true,
      enableDrag: true,
      body: DraggableScrollableSheet(
        initialChildSize: 0.95,
        minChildSize: 0.95,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return WhatsappCampaign(
            controller: controller,
          );
        },
      ),
      onClose: () {
        _clearAllSelectedData(controller);
      },
    );
  }

  _whatsappAllSheet({required LeadsController controller}) {
    return CommonBottomSheet.show(
      body: const WhatsappAll(),
      onClose: () {
        _clearAllSelectedData(controller);
      },
    );
  }

  _textCampaignSheet({required LeadsController controller}) {
    return CommonBottomSheet.show(
      isDismissible: true,
      body: const SelectSmsTemplate(),
      onClose: () {
        _clearAllSelectedData(controller);
      },
    );
  }
}
