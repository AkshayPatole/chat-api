import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../profile/controller/profile_controller.dart';

class SerachByLeadTagBottom extends StatefulWidget {
  const SerachByLeadTagBottom({super.key});
  static List<String> selectedTags = [];
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return const SerachByLeadTagBottom();
      },
    );
  }

  @override
  State<SerachByLeadTagBottom> createState() => _SerachByLeadTagBottomState();
}

class _SerachByLeadTagBottomState extends State<SerachByLeadTagBottom> {
  List<String> selectedTags = [];

  @override
  void initState() {
    super.initState();
    // Initialize selectedTags with current filter from controller
    final LeadsController leadsController = Get.find<LeadsController>();
    selectedTags = List.from(leadsController.currentFilterTags);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    final LeadsController leadsController = Get.find<LeadsController>();
    controller.getAllTags();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.lightGreyColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            20.height,
            Text(
              "Filter Lead",
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.greyTextColor,
              ),
            ),
            20.height,
            10.height,
            GetBuilder<ProfileController>(
              id: Get.find<ProfileController>().tagsId,
              builder: (controller) {
                if (controller.getAllResponseModel?.tags == null) {
                  return const SizedBox.shrink();
                }

                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: controller.getAllResponseModel!.tags!.map((tag) {
                    String tagName = tag.name ?? "";
                    String tagId = tag.tagId ?? "";

                    bool isSelected = selectedTags.contains(tagId);
                    return _buildFilterChip(tagName, tagId, isSelected);
                  }).toList(),
                );
              },
            ),
            20.height,
            Row(
              children: [
                10.height,
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.skyBlueBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        LoggerService.log("Selected tags: $selectedTags");
                        Navigator.pop(context);

                        // Update the filter state in controller
                        leadsController.setFilterTags(selectedTags);

                        // Use the new filter method
                        if (selectedTags.isNotEmpty) {
                          leadsController.getAllLeadData(tags: selectedTags);
                          leadsController.getAllLeadCountStatus(
                              tagList: selectedTags);
                        } else {
                          // Clear filter if no tags selected
                          leadsController.clearFilter();
                          leadsController.getAllLeadData();
                          leadsController.getAllLeadCountStatus();
                        }
                      },
                      child: Text(
                        "Search",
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
                      textColor: AppColors.skyBlueBackgroundColor,
                      borderColor: AppColors.skyBlueBackgroundColor,
                      onPressed: () {
                        setState(() {
                          selectedTags.clear();
                        });
                        leadsController.clearFilter();
                        leadsController.getAllLeadData();
                        leadsController.getAllLeadCountStatus();
                        CommonBottomSheet.hideBottomSheet();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String tagId, bool isSelected) {
    return FilterChip(
      color: WidgetStatePropertyAll(
        isSelected ? AppColors.skyBlueBackgroundColor : AppColors.white,
      ),
      side: BorderSide(
        color: AppColors.skyBlueBackgroundColor,
        width: 1,
      ),
      checkmarkColor: AppColors.white,
      label: Text(
        label,
        style: AppTextStyle.mediumNormalText.copyWith(
          color:
              isSelected ? AppColors.white : AppColors.skyBlueBackgroundColor,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            selectedTags.add(tagId);
          } else {
            selectedTags.remove(tagId);
          }
        });
      },
    );
  }
}
 