import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../controller/profile_controller.dart';
import 'profile_info_widget.dart';

class OfficialDetailsWidget extends StatelessWidget {
  final String empId;
  final String role;
  final String designation;
  final String location;
  final String department;
  final String manager;
  const OfficialDetailsWidget(
      {super.key,
      required this.empId,
      required this.role,
      required this.designation,
      required this.location,
      required this.department,
      required this.manager});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.height,
          Text(
            'EMPLOYMENT DETAILS',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.officialDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Emp ID',
                    value: empId,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.officialDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Role',
                    value: role,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Designation',
                    value: designation,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.officialDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Location',
                    value: location,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Department',
                    value: department,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.officialDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Reporting Manager',
                    value: manager,
                  ),
                ),
                const Expanded(child:  SizedBox()),
              ],
            ),
          ),
          100.height,
        ],
      ),
    );
  }
}
