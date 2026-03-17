import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/theme_controller.dart';
import '../controller/campaigns_controller.dart';

class CampaignTabs extends StatelessWidget {
  const CampaignTabs({super.key});

  List<Widget> getSortedTabs(CampaignsController controller) {
    List<Map<String, dynamic>> tabData = [
      {
        'title': 'All',
        'count': controller.campaignResponseModelCount?.totalCampaignCount ?? 0,
        'type': 'ALL'
      },
      {
        'title': 'WhatsApp',
        'count': controller.getCampaignCountByType("WHATSAPP"),
        'type': 'WHATSAPP'
      },
      {
        'title': 'Text',
        'count': controller.getCampaignCountByType("TEXT"),
        'type': 'TEXT'
      },
      {
        'title': 'RoboCall',
        'count': controller.getCampaignCountByType("robo_call"),
        'type': 'ROBOCALL'
      },
    ];

    // Sort by count in descending order
    tabData.sort((a, b) => b['count'].compareTo(a['count']));

    return tabData.asMap().entries.map((entry) {
      int sortedIndex = entry.key; // This is the new sorted position
      Map<String, dynamic> tab = entry.value;

      return GestureDetector(
        onTap: () {
          controller.tabController.animateTo(sortedIndex);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: controller.selectedTabsIndex == sortedIndex
                ? AppColors.skyBlueBackgroundColor
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: controller.selectedTabsIndex == sortedIndex
                  ? AppColors.skyBlueBackgroundColor
                  : AppColors.lightGrey,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tab['title'],
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: controller.selectedTabsIndex == sortedIndex
                      ? Colors.white
                      : AppColors.tabBarUnselctedColor,
                ),
              ),
              6.width,
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: controller.selectedTabsIndex == sortedIndex
                      ? Colors.white.withOpacity(0.2)
                      : AppColors.lightGreyColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tab['count']}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: controller.selectedTabsIndex == sortedIndex
                        ? Colors.white
                        : AppColors.textGreyColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final CampaignsController campaignsController =
        Get.find<CampaignsController>();
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();
    return GetBuilder<CampaignsController>(
        id: campaignsController.campaignKey,
        builder: (controller) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: GetBuilder<ThemeController>(
                      id: themeController.themeId,
                      builder: (themeCtrl) => TabBar(
                        controller: controller.tabController,
                        isScrollable: true,
                        tabAlignment: TabAlignment.start,
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.only(right: 10),
                        indicatorColor: AppColors.transparent,
                        unselectedLabelColor: AppColors.tabBarUnselctedColor,
                        dividerColor: Colors.transparent,
                        dividerHeight: 0.5,
                        tabs: getSortedTabs(controller),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreyColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const InkWell(
                        child: Icon(
                          Icons.filter_list,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              5.height,
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.lightGreyColor,
              ),
            ],
          );
        });
  }
}