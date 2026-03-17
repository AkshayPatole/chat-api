// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/campaigns/controller/campaigns_controller.dart';
import 'package:baap_crm_app/features/campaigns/widgets/compaign_shimmer.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../profile/controller/theme_controller.dart';

class CampaignLeadsList extends StatefulWidget {
  const CampaignLeadsList({super.key});

  @override
  State<CampaignLeadsList> createState() => _CampaignLeadsListState();
}

class _CampaignLeadsListState extends State<CampaignLeadsList> {
  final ScrollController _scrollController = ScrollController();
  late CampaignsController _campaignsController;

  @override
  void initState() {
    super.initState();
    _campaignsController = Get.find<CampaignsController>();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user is 200px from the bottom
      _campaignsController.loadMoreCampaigns();
    }
  }

  @override
  Widget build(BuildContext context) {
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();
    return GetBuilder<CampaignsController>(
      id: CampaignsController().campaignKey,
      builder: (controller) {
        if (controller.isLoadingCampaigns && controller.currentCampaigns.isEmpty) {
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: 6,
            itemBuilder: (context, index) {
              return const CampaignShimmerItem();
            },
          );
        }

        if (controller.currentCampaigns.isEmpty &&
            !controller.isLoadingCampaigns) {
          return Center(
            child: GetBuilder<ThemeController>(
              id: themeController.themeId,
              builder: (themeCtrl) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                  ),
                  10.height,
                  Text(
                    "No campaigns found",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator.adaptive(
          color: AppColors.skyBlueBackgroundColor,
          onRefresh: controller.refreshCampaigns,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: controller.currentCampaigns.length +
                (controller.hasMoreData ? 1 : 0),
            itemBuilder: (context, index) {
              // Show loading indicator at the bottom when loading more
              if (index == controller.currentCampaigns.length) {
                return controller.isLoadingMore
                    ? Center(
                        child: SizedBox(
                          height: 25,
                          width: 25,
                          child: CircularProgressIndicator(
                            color: AppColors.skyBlueBackgroundColor,
                            strokeWidth: 3,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              }

              final campaign = controller.currentCampaigns[index];

              Widget campaignIcons(String iconType, {Color? color}) {
                switch (iconType.toLowerCase()) {
                  case 'whatsapp':
                    return SvgPicture.asset(
                      height: 23,
                      AppImages.greenWhatsAppIcon,
                      color: color ?? AppColors.greenIconsColor,
                    );
                  case 'text':
                    return SvgPicture.asset(
                      height: 23,
                      AppImages.greenMessangerIcon,
                      color: color ?? AppColors.blueIconsColor,
                    );
                  case 'robo_call':
                    return SvgPicture.asset(
                      height: 23,
                      AppImages.roboCallIcon,
                    );
                  case 'calling':
                    return SvgPicture.asset(
                      height: 23,
                      AppImages.callIcon,
                      color: color ?? AppColors.redColorDark,
                    );
                  default:
                    return Icon(Icons.campaign, color: color ?? AppColors.black);
                }
              }

              Color statusColor(String? status) {
                switch (status?.toUpperCase()) {
                  case 'INPROGRESS':
                    return AppColors.warningToastBgColor;
                  case 'ACTIVE':
                    return AppColors.black;
                  case 'SCHEDULED':
                    return AppColors.darkBlueclr;
                  case 'COMPLETED':
                    return AppColors.greenIconsColor;
                  case 'DRAFT':
                    return AppColors.textGreyColor;
                  default:
                    return AppColors.black;
                }
              }

              return InkWell(
                onTap: () {
                  LocalStorageKeyStrings.appNavKey.currentContext?.push(
                    AppRouter.campaignLeadScreen,
                    extra: {
                      'campaignId': campaign.campaignId.toString(),
                      'campaignTitle': campaign.campaignName ?? 'Campaign',
                    },
                  );
                },
                child: Column(
                  children: [
                    ListTile(
                      leading: Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: campaignIcons(campaign.type.toString()),
                      ),
                      title: Text(
                        (campaign.campaignName?.trim() ?? 'Unnamed Campaign'),
                        style: AppTextStyle.largeHeader.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        "${campaign.leadCount} ${campaign.leadCount == "1" ? 'Lead' : 'Leads'}",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          11.height,
                          Text(
                            campaign.status?.toUpperCase() ?? 'UNKNOWN',
                            style: AppTextStyle.largeNormalText.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1,
                              fontSize: 16,
                              color: statusColor(campaign.status),
                            ),
                          ),
                          5.height,
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (campaign.isScheduled == true &&
                                  campaign.scheduledDate != null) ...[
                                Text(
                                  DateTimeConversion.formatShiftLogsDate(
                                      campaign.scheduledDate.toString()),
                                  style: AppTextStyle.smallHeader.copyWith(
                                      color: AppColors.lightGreyColor,
                                      height: 1),
                                ),
                              ] else ...[
                                Text(
                                  DateTimeConversion.formatShiftLogsDate(
                                      campaign.createdAt.toString()),
                                  style: AppTextStyle.smallHeader.copyWith(
                                      color: AppColors.lightGreyColor,
                                      height: 1),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(
                        color: AppColors.lightGreyColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
