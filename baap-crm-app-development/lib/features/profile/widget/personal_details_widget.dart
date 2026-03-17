import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/profile_controller.dart';
import 'profile_info_widget.dart';

class PersonalDetailsWidget extends StatelessWidget {
  final String name;
  final String phoneNumber;
  final String dateOfBirth;
  final String bloodGroup;
  final String gender;
  final String house;
  final String village;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  const PersonalDetailsWidget(
      {super.key,
      required this.name,
      required this.phoneNumber,
      required this.dateOfBirth,
      required this.bloodGroup,
      required this.gender,
      required this.house,
      required this.village,
      required this.city,
      required this.state,
      required this.country,
      required this.zipCode});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.height,
          Text(
            'PERSONAL DETAILS',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Name',
                    value: name,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Phone No',
                    value: phoneNumber,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Date of Birth',
                    value: dateOfBirth,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Blood Group',
                    value: bloodGroup,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Gender',
                    value: gender,
                  ),
                ),
              ],
            ),
          ),
          26.height,
           Text(
            'ADDRESS',
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'House/Blg',
                    value: house,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Locality / Village',
                    value: village,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'City',
                    value: city,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'State',
                    value: state,
                  ),
                ),
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Country',
                    value: country,
                  ),
                ),
              ],
            ),
          ),
          16.height,
          GetBuilder<ProfileController>(
            id: controller.personalDetailsId,
            builder: (_) => Row(
              children: [
                Expanded(
                  child: ProfileInfoItem(
                    title: 'Zip Code',
                    value: zipCode,
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
          100.height,
        ],
      ),
    );
  }
}
