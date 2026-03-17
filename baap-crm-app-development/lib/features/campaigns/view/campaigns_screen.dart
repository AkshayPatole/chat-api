// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/campaigns/controller/campaigns_controller.dart';
import 'package:baap_crm_app/features/campaigns/widgets/campaign_tabs.dart';
import 'package:baap_crm_app/features/home/widget/call_count_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../../home/widget/header_widget.dart';
import '../widgets/campaign_leads_list.dart';
import '../widgets/lead_status_shimmer.dart';

class CampaignsScreen extends StatefulWidget with ExitAppMixin {
  const CampaignsScreen({super.key});

  @override
  State<CampaignsScreen> createState() => _CampaignsScreenState();
}

class _CampaignsScreenState extends State<CampaignsScreen> {
  late final ThemeController themeController;
  late final CampaignsController campaignsController;
  final BottomNavBarController bottomNavBarController =
      BottomNavBarController.to();

  @override
  void initState() {
    super.initState();
    themeController = Get.find<ThemeController>();
    campaignsController = Get.find<CampaignsController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      campaignsController.getAllCampaignCountStatus();
      campaignsController.getAllCampaigns();
    });
  }

  @override
  void dispose() {
    Get.delete<CampaignsController>();
    super.dispose();
  }

  // Method to calculate total campaign count
  int? getTotalCampaignCount() {
    final totalCount =
        campaignsController.campaignResponseModelCount?.totalCampaignCount;
    return totalCount;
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
          builder: (_) => Scaffold(
            body: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      color: AppColors.skyBlueBackgroundColor,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          10.height,
                          GetBuilder<CampaignsController>(
                            id: campaignsController.campaignCountKey,
                            builder: (controller) {
                              return HeaderWidget(
                                title: "CAMPAIGN",
                                campaignCount:
                                    getTotalCampaignCount().toString(),
                                showAddLeadButton: true,
                              );
                            },
                          ),
                          8.height,
                          GetBuilder<CampaignsController>(
                            id: campaignsController.campaignCountKey,
                            builder: (controller) {
                              if (controller.isLoadingCount) {
                                return const SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      ShimmerCallCountWidget(type: "CALL"),
                                      ShimmerCallCountWidget(type: "WHATSAPP"),
                                      ShimmerCallCountWidget(type: "TEXT"),
                                      ShimmerCallCountWidget(type: "ROBOCALL"),
                                    ],
                                  ),
                                );
                              }

                              return Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CallCountWidget(
                                          type: "All",
                                          count: controller
                                                  .campaignResponseModelCount
                                                  ?.totalCampaignCount ??
                                              0,
                                        ),
                                        ...List.generate(
                                          controller.campaignResponseModelCount
                                                  ?.data?.length ??
                                              0,
                                          (index) {
                                            final campaign = controller
                                                .campaignResponseModelCount
                                                ?.data?[index];

                                            // Replace "robo_call" with "RoboCall"
                                            String campaignType =
                                                campaign?.campaignType ?? "--";
                                            if (campaignType.toLowerCase() ==
                                                "robo_call") {
                                              campaignType = "RoboCall";
                                            }

                                            return CallCountWidget(
                                              type: campaignType,
                                              count: campaign?.count ?? 0,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    12.height,
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: CampaignTabs(),
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: campaignsController.tabController,
                        children: const [
                          CampaignLeadsList(),
                          CampaignLeadsList(),
                          CampaignLeadsList(),
                          CampaignLeadsList(),
                        ],
                      ),
                    ),
                  ],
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
                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: BottomNavBar(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
