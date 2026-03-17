// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class FollowUpDetailsWidget extends StatelessWidget {
  const FollowUpDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LeadsController leadsController = Get.find<LeadsController>();
    return GetBuilder<LeadsController>(
      id: leadsController.checkBoxKey,
      builder: (controller) {
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: controller.followUpList.length,
          itemBuilder: (context, index) {
            final followUpDetails = controller.followUpList[index];
            final isSelected = controller.selectedItems.contains(index);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (controller.isCheck)
                        Checkbox(
                          value: isSelected,
                          activeColor: AppColors.skyBlueBackgroundColor,
                          side: BorderSide(
                              color: AppColors.skyBlueBackgroundColor,
                              width: 1),
                          onChanged: (value) => controller
                              .toogleItemSelection(index, value, leadId: ""),
                          //pass here proper lead Id please
                        ),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              followUpDetails['userName'],
                              style: AppTextStyle.largeHeader
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            4.height,
                            Text(
                              followUpDetails['userNumber'],
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SvgPicture.asset(followUpDetails["incomingCallIcon"]),
                          4.height,
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              followUpDetails['callTime'],
                              style: AppTextStyle.smallNormalText.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.lightGreyColor),
                            ),
                          ),
                        ],
                      ),
                      30.width,
                      Row(
                        children: [
                          SvgPicture.asset(
                            followUpDetails['callIcon'],
                            color: AppColors.textGreyColor,
                          ),
                          10.width,
                          SvgPicture.asset(
                            followUpDetails['whatsAppIcon'],
                            color: AppColors.textGreyColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Divider(color: AppColors.lightGreyColor),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
