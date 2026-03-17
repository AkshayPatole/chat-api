
import 'package:baap_crm_app/features/lead/widget/additional_details_widget.dart';
import 'package:baap_crm_app/features/lead/widget/lead_header_widget.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../../home/widget/custom_tab_widget.dart';
import '../controller/lead_controller.dart';
import '../widget/action_view_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../widget/custom_lead_textfiled_widget.dart';
import '../widget/follow_up_list_widget.dart';
import '../widget/get_all_notes.dart';
import '../widget/lead_details_shimmer_widget.dart';
import '../widget/lead_history_widget.dart';

class LeadDetailScreen extends StatefulWidget {
  final String? leadId;
  const LeadDetailScreen({this.leadId, super.key});

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> {
  LeadDetailController controller = Get.find();
  final TextEditingController myTextController = TextEditingController();
  BottomNavBarController bottomNavController =
      Get.find<BottomNavBarController>();

  @override
  void initState() {
    super.initState();
    controller.updateLeadId(widget.leadId.toString());
    controller.initializeData();
    controller.currentTabIndex = 0;
    controller.tabController.animateTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: false,
      right: false,
      bottom: true,
      child: GetBuilder<LeadDetailController>(
        id: controller.mainRefreshKey,
        builder: (controller) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColors.white,
            body: _buildContent(),
            bottomNavigationBar: controller.currentTabIndex == 2
                ? const SizedBox.shrink()
                : Container(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    child: SafeArea(
                      child: CustomChatInput(
                        controller: myTextController,
                        phoneNumber: controller.leadPhone,
                        leadId: widget.leadId.toString(),
                        statusId: controller.selectedStatusId,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    return GetBuilder<LeadDetailController>(
      id: controller.leadDetailsKey,
      builder: (controller) {
        if (controller.response == null || controller.response?.lead == null) {
          return const LeadDetailShimmer();
        }

        final lead = controller.response!.lead!;
        final name = "${lead.firstName ?? ""} ${lead.lastName ?? ""}".trim();
        final displayName = name.isEmpty ? "--" : name;

        return Column(
          children: [
            LeadHeaderWidget(
              leadName: displayName,
              interstedIn: lead.interestedIn?.toString() ?? "--",
              leadEmail: lead.email?.toString() ?? "--",
              leadGender: lead.gender?.toString() ?? "--",
              leadLocation: lead.location?.toString() ?? "--",
              leadMobileNumber: lead.phoneNumber ?? "--",
              leadStatus: lead.statusName ?? "--",
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildLeadDetailTabs(controller),
                    Expanded(
                      child: TabBarView(
                        controller: controller.tabController,
                        children: [
                          // Wrap AdditionalDetailsWidget with GetBuilder
                          GetBuilder<LeadDetailController>(
                            id: controller.personalDetailsKey,
                            builder: (controller) {
                              return GetBuilder<LeadDetailController>(
                                id: controller.addressDetailsKey,
                                builder: (controller) {
                                  final lead = controller.response?.lead;

                                  return AdditionalDetailsWidget(
                                    leadTags: controller.leadTags,
                                    leadSource:
                                        lead?.sourceName.toString() ?? "--",
                                    businessname:
                                        lead?.businessName?.toString() ?? "--",
                                    dateOfBirth: lead?.dateOfBirth != null
                                        ? DateTimeConversion.formatDateLead(
                                            lead!.dateOfBirth)
                                        : '--',
                                    firstName: lead?.firstName ?? "--",
                                    lastName:
                                        lead?.lastName?.toString() ?? "--",
                                    middleName:
                                        lead?.middleName?.toString() ?? "--",
                                    city: lead?.city?.toString() ?? "--",
                                    country: lead?.country?.toString() ?? "--",
                                    houseNo:
                                        lead?.addressLine1?.toString() ?? "--",
                                    locality:
                                        lead?.addressLine2?.toString() ?? "--",
                                    state: lead?.state?.toString() ?? "--",
                                    zipCode: lead?.zipCode?.toString() ?? "--",
                                    controller: controller,
                                  );
                                },
                              );
                            },
                          ),
                          _buildFollowUpsView(),
                          _buildActionsView(),
                          _buildGetAllNotes(),
                          _getLeadHistoryWidget()
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Widget _buildLeadDetailTabs(LeadDetailController controller) {
    return GetBuilder<LeadDetailController>(
      id: controller.id,
      builder: (controller) {
        return Container(
          color: AppColors.transparent,
          child: TabBar(
            tabAlignment: TabAlignment.start,
            controller: controller.tabController,
            isScrollable: true,
            padding: EdgeInsets.zero,
            labelPadding: const EdgeInsets.only(right: 20),
            indicatorColor: AppColors.transparent,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.tabBarUnselctedColor,
            dividerColor: AppColors.textGreyColor,
            dividerHeight: 0.5,
            onTap: (index) {
              FocusScope.of(context).unfocus();
              controller.changeTab(index);
              if (index == 1) {
                controller.getAllLogsItem();
              }
              if (index == 3) {
                controller.getAllNotes();
              }
              if (index == 4) {
                controller.getLeadHistory();
              }
            },
            tabs: [
              CustomTabWidget(
                  title: "Additional Details",
                  index: 0,
                  selectedIndex: controller.currentTabIndex),
              CustomTabWidget(
                  title: "Follow-ups",
                  index: 1,
                  selectedIndex: controller.currentTabIndex),
              CustomTabWidget(
                  title: "Actions",
                  index: 2,
                  selectedIndex: controller.currentTabIndex),
              CustomTabWidget(
                  title: "Notes",
                  index: 3,
                  selectedIndex: controller.currentTabIndex),
              CustomTabWidget(
                  title: "Leads History",
                  index: 4,
                  selectedIndex: controller.currentTabIndex)
            ],
          ),
        );
      },
    );
  }

  Widget _buildFollowUpsView() {
    return GetBuilder<LeadDetailController>(
        id: controller.selectFollowUpKey,
        builder: (controller) {
          return FollowUpListWidget(controller: controller);
        });
  }

  Widget _buildActionsView() {
    return GetActionsViewWidget(controller: controller);
  }

  Widget _buildGetAllNotes() {
    return GetAllNotes(
      controller: controller,
    );
  }

  Widget _getLeadHistoryWidget() {
    LoggerService.log("Getting lead history widget");
    return LeadHistoryWidget(controller: controller);
  }

  @override
  void dispose() {
    myTextController.dispose();
    controller.clearAllActionValues();
    super.dispose();
  }
}
