import 'package:baap_crm_app/features/home/widget/custom_tab_widget.dart';
import 'package:baap_crm_app/features/profile/widget/crm_setting_widget.dart';
import 'package:baap_crm_app/features/profile/widget/official_details_widget.dart';
import 'package:baap_crm_app/features/profile/widget/personal_details_widget.dart';
import 'package:baap_crm_app/features/profile/widget/profile_header_widget.dart';
import 'package:baap_crm_app/features/profile/widget/theme_selector_widget.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../controller/profile_controller.dart';
import '../controller/theme_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    controller.resetToFirstTab();
    controller.getProfileData();

    return SafeArea(
      bottom: true,
      left: false,
      right: false,
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        resizeToAvoidBottomInset: true,
        body: GetBuilder<ProfileController>(
          id: controller.profileIdKey,
          builder: (controller) {
            return _buildProfileContent(controller);
          },
        ),
      ),
    );
  }

  // Helper method to safely get string values with fallback
  String _safeString(String? value) {
    return (value?.trim().isEmpty ?? true) ? "--" : value!;
  }

  // Helper method to get full name from controller's processed data
  String _getFullName(ProfileController controller) {
    return _safeString(controller.name);
  }


  Widget _buildProfileContent(ProfileController controller) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(controller),
              _buildTabs(controller),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildTabViews(controller),
                ),
              ),
            ],
          ),
          _buildBackgroundImage(),
          _buildEditButton(controller),
        ],
      ),
    );
  }

  Widget _buildHeader(ProfileController controller) {
    return GetBuilder<ThemeController>(
      id: ThemeController().themeId,
      builder: (_) => ProfileHeaderWidget(
        name: _getFullName(controller),
        organization: GetStorage().read(LocalStorageKeyStrings.clientName),
        phoneNumber: _safeString(controller.phone),
        role: _safeString(controller.role),
        controller: controller,
      ),
    );
  }

  Widget _buildTabs(ProfileController controller) {
    return GetBuilder<ProfileController>(
      id: controller.id,
      builder: (controller) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: TabBar(
          tabAlignment: TabAlignment.start,
          controller: controller.tabController,
          isScrollable: true,
          padding: EdgeInsets.zero,
          labelPadding: const EdgeInsets.symmetric(horizontal: 10),
          indicator: const BoxDecoration(),
          labelColor: AppColors.primaryColor,
          unselectedLabelColor: AppColors.tabBarUnselctedColor,
          dividerColor: Colors.grey,
          dividerHeight: 0.5,
          onTap: controller.changeTab,
          tabs: [
            CustomTabWidget(
                title: "Personal",
                index: 0,
                selectedIndex: controller.selectedTabIndex),
            CustomTabWidget(
                title: "Official Details",
                index: 1,
                selectedIndex: controller.selectedTabIndex),
            CustomTabWidget(
                title: "CRM Settings",
                index: 2,
                selectedIndex: controller.selectedTabIndex),
            CustomTabWidget(
                title: "Theme Settings",
                index: 3,
                selectedIndex: controller.selectedTabIndex),
          ],
        ),
      ),
    );
  }

  Widget _buildTabViews(ProfileController controller) {
    return TabBarView(
      controller: controller.tabController,
      children: [
        _buildPersonalTab(controller),
        _buildOfficialTab(controller),
        const CrmSettingWidget(),
        const ThemeSelectionWidget(),
      ],
    );
  }

  Widget _buildPersonalTab(ProfileController controller) {
    return GetBuilder<ProfileController>(
      id: controller.personalDetailsId,
      builder: (controller) => PersonalDetailsWidget(
        name: _safeString(controller.name),
        phoneNumber: _safeString(controller.phone),
        dateOfBirth: _safeString(
            DateTimeConversion.formatDateLead(controller.dob.toString())),
        gender: _safeString(controller.gender),
        bloodGroup: _safeString(controller.bloodGroup),
        house: _safeString(controller.house),
        village: _safeString(controller.locality),
        city: _safeString(controller.city),
        state: _safeString(controller.state),
        country: _safeString(controller.country),
        zipCode: _safeString(controller.zipCode),
      ),
    );
  }

  Widget _buildOfficialTab(ProfileController controller) {
    return GetBuilder<ProfileController>(
      id: controller.officialDetailsId,
      builder: (controller) => OfficialDetailsWidget(
        empId: _safeString(controller.empId),
        role: _safeString(controller.role),
        designation: _safeString(controller.designation),
        department: _safeString(controller.department),
        manager: _safeString(controller.reportingManager),
        location: _safeString(controller.location),
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Positioned(
      bottom: 0,
      child: Builder(
        builder: (context) => SvgPicture.asset(
          AppImages.skyBlueBackgroundImage,
          width: MediaQuery.of(context).size.width,
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }

  Widget _buildEditButton(ProfileController controller) {
    return GetBuilder<ProfileController>(
      id: controller.id,
      builder: (controller) {
        if (controller.selectedTabIndex != 0) return const SizedBox.shrink();

        return Positioned(
          bottom: 25,
          right: 20,
          child: GetBuilder<ThemeController>(
            id: ThemeController().themeId,
            builder: (_) => GestureDetector(
              onTap: controller.openEditBottomSheet,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.skyBlueBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: SvgPicture.asset(AppImages.corePencileIcon),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}