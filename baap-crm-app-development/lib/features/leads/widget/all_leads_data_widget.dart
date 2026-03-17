// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/theme_controller.dart';
import '../controller/leads_controller.dart';
import '../model/leads_response_model.dart';
import 'package:go_router/go_router.dart';

class AllLeadsDataWidget extends StatefulWidget {
  const AllLeadsDataWidget({super.key});

  @override
  State<AllLeadsDataWidget> createState() => _AllLeadsDataWidgetState();
}

class _AllLeadsDataWidgetState extends State<AllLeadsDataWidget> {
  late ScrollController _scrollController;
  late LeadsController _leadsController;
  late ThemeController themeController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _leadsController = Get.find<LeadsController>();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {
    if (!_leadsController.isLoading && _leadsController.hasMoreData) {
      Map<String, dynamic>? currentTab = _leadsController.getCurrentTabInfo();
      String? selectedStatus = currentTab?['status'];

      await _leadsController.getAllLeadData(
        status: selectedStatus == 'all' ? null : selectedStatus,
        page: _leadsController.currentPage + 1,
      );
    }
  }

  Future<void> _onRefresh() async {
    Map<String, dynamic>? currentTab = _leadsController.getCurrentTabInfo();
    String? selectedStatus = currentTab?['status'];

    _leadsController.currentPage = 1;
    _leadsController.hasMoreData = true;

    await _leadsController.getAllLeadData(
      status: selectedStatus == 'all' ? null : selectedStatus,
    );
  }

  Widget _buildLeadItem(BuildContext context, LeadsController controller,
      Lead details, int index) {
    final isSelected = controller.selectedItems.contains(index);
    themeController = Get.find<ThemeController>();
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push(AppRouter.leadDetailsScreen, extra: details.id);
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed checkbox container to prevent laout issues
                GetBuilder<ThemeController>(
                  id: themeController.themeId,
                  builder: (themeCtrl) => Container(
                    width: 40,
                    alignment: Alignment.centerLeft,
                    child: Checkbox(
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      value: isSelected,
                      activeColor: AppColors.skyBlueBackgroundColor,
                      side: BorderSide(
                        color: AppColors.skyBlueBackgroundColor,
                        width: 1,
                      ),
                      onChanged: (value) => controller.toogleItemSelection(
                        index,
                        value,
                        leadId: details.id?.toString() ?? '',
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${details.firstName?.capitalizeEachWord() ?? ""} ${details.lastName?.capitalizeEachWord() ?? ""}"
                                .trim()
                                .isEmpty
                            ? "Unknown"
                            : "${details.firstName?.capitalizeEachWord() ?? ""} ${details.lastName?.capitalizeEachWord() ?? ""}"
                                .trim(),
                        style: AppTextStyle.largeHeader.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      5.height,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            details.phoneNumber ?? "No number",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () {
                                  final phoneNumber = details.phoneNumber;
                                  if (phoneNumber != null &&
                                      phoneNumber.isNotEmpty) {
                                    controller.handleCallAction(
                                      phoneNumber: phoneNumber,
                                      leadId: details.id,
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(
                                    AppImages.phoneIcon,
                                    height: 23,
                                    width: 20,
                                    color: AppColors.textGreyColor,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  ConfigurationService configurationService =
                                      ConfigurationService();
                                  configurationService
                                      .openWhatsAppMessageBottomSheet(
                                    leadId: details.id.toString(),
                                    mobileNumber:
                                        details.phoneNumber.toString(),
                                    context: context,
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(
                                    AppImages.whatAppColorIcon,
                                    height: 23,
                                    width: 20,
                                    color: AppColors.textGreyColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 8),
            child: Divider(
              color: AppColors.lightGreyColor,
              height: 1,
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LeadsController>(
      id: _leadsController.allLeadsKey,
      builder: (controller) {
        if (!controller.isDataLoaded) {
          return const SizedBox.shrink();
        }

        List<Lead> leads = controller.getCurrentLeads();
        Map<String, dynamic>? currentTab = controller.getCurrentTabInfo();

        // Show loading indicator for initial load
        if (controller.isLoading && controller.allLeads.isEmpty) {
          return Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  16.height,
                  const Text("Loading Leads..."),
                ],
              ),
            ),
          );
        }

        // Show empty state
        if (leads.isEmpty && !controller.isLoading) {
          return Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const DataNotFoundWidget(),
                  if (currentTab != null && currentTab['status'] != 'all') ...[
                    16.height,
                    // Text(
                    //   'No leads found for ${currentTab['title']}',
                    //   style: AppTextStyle.mediumNormalText.copyWith(
                    //     color: AppColors.textGreyColor,
                    //     fontSize: 14,
                    //     fontWeight: FontWeight.w500,
                    //   ),
                    // ),
                  ],
                ],
              ),
            ),
          );
        }

        // Main ListView with RefreshIndicator
        return Expanded(
          child: GetBuilder<LeadsController>(
            id: controller.checkBoxKey,
            builder: (controller) => RefreshIndicator.adaptive(
              onRefresh: _onRefresh,
              color: AppColors.skyBlueBackgroundColor,
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 60),
                itemCount: leads.length + (controller.hasMoreData ? 1 : 0),
                itemBuilder: (context, index) {
                  // Show loading indicator at the bottom when loading more
                  if (index == leads.length) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.center,
                      child: controller.isLoading
                          ? CircularProgressIndicator(
                              color: AppColors.skyBlueBackgroundColor,
                            )
                          : const SizedBox.shrink(),
                    );
                  }

                  // Regular lead item
                  final details = leads[index];
                  return _buildLeadItem(context, controller, details, index);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
