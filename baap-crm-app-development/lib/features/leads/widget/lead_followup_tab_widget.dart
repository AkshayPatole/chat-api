import 'package:baap_crm_app/features/leads/widget/serach_by_lead_tag_bottom.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';

import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/theme_controller.dart';

class LeadFollowupTabWidget extends StatelessWidget {
  const LeadFollowupTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LeadsController leadsController = Get.find<LeadsController>();
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();

    return GetBuilder<LeadsController>(
      id: leadsController.allLeadsKey,
      builder: (controller) {
        if (!controller.isDataLoaded) {
          return const SizedBox.shrink();
        }

        List<Map<String, dynamic>> dynamicTabs = controller.getDynamicTabs();

        return GetBuilder<ThemeController>(
          id: themeController
              .themeId, // Add your theme controller's update key here
          builder: (themeCtrl) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      GetBuilder<LeadsController>(
                        id: leadsController.checkBoxKey,
                        builder: (controller) {
                          return Transform.scale(
                            scale: 1,
                            child: Checkbox(
                              value: controller.isCheck,
                              onChanged: controller.toogleCheck,
                              activeColor: AppColors.skyBlueBackgroundColor,
                              side: BorderSide(
                                color: AppColors.skyBlueBackgroundColor,
                                width: 1,
                              ),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                          );
                        },
                      ),
                      Expanded(
                        child: GetBuilder<LeadsController>(
                          id: controller.leadCountKey,
                          builder: (controller) {
                            if (dynamicTabs.isEmpty) {
                              return Center(
                                child: Text(
                                  'No tabs available',
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }

                            return SingleChildScrollView(
                              padding: EdgeInsets.zero,
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Custom tab implementation with theme support
                                  Row(
                                    children: dynamicTabs
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      int index = entry.key;
                                      Map<String, dynamic> tabData =
                                          entry.value;

                                      return GestureDetector(
                                        onTap: () {
                                          controller.changeFollowUpIndex(index);
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 5),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: controller.selectedIndex ==
                                                    index
                                                ? AppColors
                                                    .skyBlueBackgroundColor
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                              color: controller.selectedIndex ==
                                                      index
                                                  ? AppColors
                                                      .skyBlueBackgroundColor
                                                  : AppColors.lightGrey,
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                tabData['title'] ?? 'UNKNOWN',
                                                style: AppTextStyle.mediumHeader
                                                    .copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: controller
                                                              .selectedIndex ==
                                                          index
                                                      ? Colors.white
                                                      : AppColors
                                                          .tabBarUnselctedColor,
                                                ),
                                              ),
                                              6.width,
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: controller
                                                              .selectedIndex ==
                                                          index
                                                      ? Colors.white
                                                          .withOpacity(0.2)
                                                      : AppColors
                                                          .lightGreyColor,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: Text(
                                                  '${tabData['count'] ?? 0}',
                                                  style: AppTextStyle
                                                      .mediumHeader
                                                      .copyWith(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: controller
                                                                .selectedIndex ==
                                                            index
                                                        ? Colors.white
                                                        : AppColors
                                                            .textGreyColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            );
                          },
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
                          child: InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.white,
                                  builder: (context) {
                                    return const SerachByLeadTagBottom();
                                  });
                            },
                            child: const Icon(
                              Icons.filter_list,
                              color: AppColors.textGreyColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                5.height,
                const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Divider(
                    height: 0.1,
                    thickness: 0.5,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}




