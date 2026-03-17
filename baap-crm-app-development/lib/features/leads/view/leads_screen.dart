// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/home/widget/call_list_shimmer_effect.dart';
import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/features/leads/widget/all_leads_data_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../../home/widget/call_count_widget.dart';
import '../../home/widget/header_widget.dart';
import '../widget/create_campaign_tab.dart';
import '../widget/lead_followup_tab_widget.dart';

class LeadsScreen extends StatefulWidget with ExitAppMixin {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  late final ThemeController themeController;
  late final LeadsController leadsController;
  final BottomNavBarController bottomNavBarController =
      BottomNavBarController.to();

  @override
  void initState() {
    super.initState();
    themeController = Get.find<ThemeController>();
    leadsController = Get.find<LeadsController>();
  }

  @override
  void dispose() {
    Get.delete<LeadsController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
          // The app will exit automatically from the mixin
          return;
        }
      },
      child: SafeArea(
        bottom: true,
        top: false,
        left: false,
        right: false,
        child: GetBuilder<ThemeController>(
          id: themeController.themeId,
          builder: (controller) => Scaffold(
            resizeToAvoidBottomInset: true,
            body: Stack(children: [
              GetBuilder<LeadsController>(
                id: leadsController.allLeadsKey,
                builder: (controller) {
                  return Column(
                    children: [
                      Container(
                        color: AppColors.skyBlueBackgroundColor,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            10.height,
                            GetBuilder<LeadsController>(
                              id: leadsController.leadCountKey,
                              builder: (controller) => HeaderWidget(
                                title: 'MY LEADS',
                                calls: controller.allLeads,
                                showAddLeadButton: true,
                              ),
                            ),
                            8.height,
                            GetBuilder<LeadsController>(
                              id: leadsController.leadCountKey,
                              builder: (controller) {
                                final statusData =
                                    controller.leadResponseModelCount?.data ??
                                        [];
                                return Padding(
                                  padding: const EdgeInsets.only(left: 10),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          CallCountWidget(
                                              type: "ALL LEADS",
                                              count: controller
                                                      .leadResponseModelCount
                                                      ?.totalLeadsCount ??
                                                  0),
                                          ...statusData
                                              .map((datum) => CallCountWidget(
                                                    type: datum.status
                                                            ?.toUpperCase() ??
                                                        "UNKNOWN",
                                                    count: datum.count ?? 0,
                                                  )),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            )
                          ],
                        ),
                      ),
                      const LeadFollowupTabWidget(),
                      10.height,
                      GetBuilder<LeadsController>(
                        id: leadsController.allLeadsKey,
                        builder: (controller) {
                          if (controller.isLoading) {
                            return const CallListShimmer();
                          }
                          return const AllLeadsDataWidget();
                        },
                      ),
                      // 50.height,
                    ],
                  );
                },
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  child: SvgPicture.asset(
                    AppImages.skyBlueBackgroundImage,
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: GetBuilder<LeadsController>(
                  id: leadsController.bottomUpdateKey,
                  builder: (LeadsController controller) {
                    return controller.isAnyItemSelected
                        ? const CreateCampaignTab()
                        : const BottomNavBar();
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
