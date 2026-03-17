import 'package:baap_crm_app/features/home/widget/call_list_shimmer_effect.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../home/widget/call_count_widget.dart';
import '../../home/widget/header_widget.dart';
import '../controller/campaign_lead_controller.dart';
import '../model/campaign_lead_model.dart';
import '../widgets/lead_item_widget.dart';
import '../widgets/lead_status_shimmer.dart';
import '../widgets/show_lead_details_bottom_sheet.dart';
import 'package:go_router/go_router.dart';

class CampaignLeadsScreen extends StatefulWidget {
  final String campaignId;

  const CampaignLeadsScreen({
    super.key,
    required this.campaignId,
  });

  @override
  State<CampaignLeadsScreen> createState() => _CampaignLeadsScreenState();
}

class _CampaignLeadsScreenState extends State<CampaignLeadsScreen> {
  late final CampaignLeadsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CampaignLeadsController>();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.getCampaignLeads(widget.campaignId);
      await controller.initializeCampaignData(widget.campaignId);
    });
  }

  @override
  void dispose() {
    Get.delete<CampaignLeadsController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      right: false,
      left: false,
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: AppColors.skyBlueBackgroundColor,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      20.height,
                      GetBuilder<CampaignLeadsController>(
                        id: controller.leadsKey,
                        builder: (_) => HeaderWidget(
                          title: controller.campaignDetailsResponse?.campaign
                                  ?.campaignName
                                  .toString() ??
                              "--",
                          campaignCount: controller.totalLeads.toString(),
                          showBackButton: true,
                          onBackPressed: () => LocalStorageKeyStrings
                              .appNavKey.currentContext
                              ?.pop(),
                        ),
                      ),
                      12.height,
                      GetBuilder<CampaignLeadsController>(
                        id: controller.leadsKey,
                        builder: (_) {
                          if (controller.isLoading) {
                            return const SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ShimmerCallCountWidget(type: "TOTAL"),
                                ],
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  CallCountWidget(
                                    type: "TOTAL",
                                    count: controller.totalLeads,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                          ),
                          cursorColor: AppColors.skyBlueBackgroundColor,
                          onChanged: controller.searchLeads,
                          decoration: InputDecoration(
                            hintText: "Search leads",
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: AppColors.skyBlueBackgroundColor
                                      .withOpacity(0.5)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: AppColors.skyBlueBackgroundColor
                                      .withOpacity(0.5),
                                  width: 1),
                            ),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: AppColors.skyBlueBackgroundColor
                                        .withOpacity(0.5))),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                      5.width,
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.skyBlueBackgroundColor
                                  .withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: IconButton(
                          onPressed: () {
                            _showUpdateCampaignBottomSheet(
                              CampaignName: controller
                                  .campaignLeadsResponse!.message
                                  .toString(),
                            );
                          },
                          icon: Icon(
                            Icons.edit,
                            color: AppColors.skyBlueBackgroundColor
                                .withOpacity(0.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GetBuilder<CampaignLeadsController>(
                    id: controller.leadsKey,
                    builder: (_) {
                      if (controller.isLoading) {
                        return const Expanded(child: CallListShimmer());
                      }

                      if (controller.filteredLeads.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: AppColors.skyBlueBackgroundColor,
                              ),
                              16.height,
                              Text(
                                "No leads found",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              8.height,
                              Text(
                                "Try adjusting your search or filter criteria",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator.adaptive(
                        color: AppColors.skyBlueBackgroundColor,
                        onRefresh: () => controller.getCampaignLeads(
                            widget.campaignId,
                            isRefresh: true),
                        child: ListView.builder(
                          controller: controller.scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          itemCount: controller.filteredLeads.length +
                              (controller.isPaginationLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            // Show pagination loading indicator at the end
                            if (index == controller.filteredLeads.length) {
                              return Center(
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  height: 25,
                                  width: 25,
                                  child: CircularProgressIndicator(
                                    color: AppColors.skyBlueBackgroundColor,
                                    strokeWidth: 3,
                                  ),
                                ),
                              );
                            }

                            final lead = controller.filteredLeads[index];

                            return LeadItemWidget(
                                lead: lead,
                                onTap: () =>
                                    _showLeadDetailsWithCommonBottomSheet(lead),
                                onCall: () {
                                  final phoneNumber = lead.phoneNumber;
                                  if (phoneNumber != null &&
                                      phoneNumber.isNotEmpty) {
                                    controller.handleCallAction(
                                        leadId: lead.id,
                                        phoneNumber: phoneNumber);
                                  } else {
                                    ToastServices.error("Invalid Number",
                                        "No phone number available");
                                  }
                                },
                                onWhatsApp: () {
                                  ConfigurationService configurationService =
                                      ConfigurationService();
                                  final phoneNumber = lead.phoneNumber;
                                  if (phoneNumber != null &&
                                      phoneNumber.isNotEmpty) {
                                    configurationService
                                        .openWhatsAppMessageBottomSheet(
                                            context: context,
                                            leadId: lead.id.toString(),
                                            mobileNumber: phoneNumber,
                                            whatsAppMsgController:
                                                controller.campaignMessage);
                                  } else {
                                    ToastServices.error("Invalid Number",
                                        "No WhatsApp number available");
                                  }
                                });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLeadDetailsWithCommonBottomSheet(CampaignLead lead) {
    CommonBottomSheet.show(
      body: LeadDetailsBottomSheet(lead: lead),
    );
  }

  void _showUpdateCampaignBottomSheet({
    required String CampaignName,
  }) {
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.80,
          minChildSize: 0.80,
          maxChildSize: 0.80,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Update Campaign",
                      style: AppTextStyle.largeHeader.copyWith(),
                    ),
                    20.height,
                    TitleTextFormField(
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z\s]')),
                        FilteringTextInputFormatter.deny(RegExp(r' {2,}'))
                      ],
                      title: "Campaign Name",
                      hintText: "Enter Campaign Name",
                      controller: controller.campaignName,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a campaign name';
                        }
                        if (value.trim().length < 3) {
                          return 'Campaign name must be at least 3 characters';
                        }
                        if (value.trim().length > 50) {
                          return 'Campaign name must be less than 50 characters';
                        }
                        return null;
                      },
                    ),
                    20.height,
                    TitleTextFormField(
                      title: "Campaign Message",
                      hintText: "Enter Campaign Message",
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                        FilteringTextInputFormatter.deny(RegExp(r' {2,}'))
                      ],
                      controller: controller.campaignMessage,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a campaign message';
                        }
                        return null;
                      },
                    ),
                    20.height,
                    GetBuilder<CampaignLeadsController>(
                      id: controller.selecteMemberKey,
                      builder: (controller) => TitleDropdownWidget(
                        hintText: "Select Member",
                        title: "Assign To",
                        items: controller.membersList,
                        selectedValue: controller.selectedMember,
                        onChanged: (value) {
                          controller.selectMember(value: value.toString());
                        },
                      ),
                    ),
                    10.height,
                    GetBuilder<CampaignLeadsController>(
                      id: controller.errorKey,
                      builder: (controller) {
                        if (controller.errorMessage != null) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              controller.errorMessage!,
                              style: AppTextStyle.mediumHeader
                                  .copyWith(color: Colors.red.shade700),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const Spacer(),
                    PrimaryElevatedButton(
                      label: "Update",
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          try {
                            await controller.updateCampaign(
                              campaignName: controller.campaignName.text,
                              campaignMessage: controller.campaignMessage.text,
                              assignToId: controller.selectedMemberId,
                            );
                            // ignore: use_build_context_synchronously
                            Navigator.pop(context);
                          } catch (e) {
                            // Error handling is already done in updateCampaign method
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
