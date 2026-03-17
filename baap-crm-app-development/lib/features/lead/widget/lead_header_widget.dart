import 'package:baap_crm_app/features/home/controller/home_controller.dart';
import 'package:baap_crm_app/features/home/model/call_model.dart';
import 'package:baap_crm_app/features/lead/widget/details_bottom_sheet.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/constants/enum_constant.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/lead_controller.dart';
import 'create_note_widget.dart';

class LeadHeaderWidget extends StatelessWidget {
  final String leadName;
  final String leadMobileNumber;
  final String leadStatus;
  final String interstedIn;
  final String leadLocation;
  final String leadGender;
  final String leadEmail;

  const LeadHeaderWidget({
    super.key,
    required this.leadName,
    required this.leadMobileNumber,
    required this.leadStatus,
    required this.interstedIn,
    required this.leadLocation,
    required this.leadGender,
    required this.leadEmail,
  });

  @override
  Widget build(BuildContext context) {
    final LeadDetailController controller = Get.find<LeadDetailController>();
    final HomeController homeController = Get.put(HomeController());

    return GetBuilder<LeadDetailController>(
      id: controller.leadDetailsKey,
      builder: (controller) {
        final lead = controller.response?.lead;
        final leadName = lead != null
            ? "${lead.firstName ?? ""} ${lead.lastName ?? ""}".trim()
            : "--";

        final callItem = CallItem(
          name: leadName.isEmpty ? '--' : leadName,
          phoneNumber: lead?.phoneNumber ?? '--',
          callType: CallType.incoming,
          initial: leadName.isNotEmpty ? leadName[0].toUpperCase() : '--',
          initialBgColor: AppColors.skyBlueBackgroundColor,
          timestamp: DateTime.now(),
        );

        final displayName = leadName.isEmpty ? "--" : leadName;

        return Container(
          color: AppColors.skyBlueBackgroundColor,
          child: Padding(
            padding: const EdgeInsets.only(
                top: 10.0, left: 20, right: 20, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                36.height,
                _buildLeadHeader(context, controller, displayName,
                    lead?.phoneNumber ?? "--"),
                6.height,
                Row(
                  children: [
                    Row(
                      children: List.generate(
                        AppImages.leadHeaderImages.length,
                        (i) => InkWell(
                          onTap: () {
                            if (i == 0) {
                              CommonBottomSheet.show(
                                body: CreateNoteWidget(controller: controller),
                                onClose: () => controller.clearNoteFields(),
                              );
                            } else if (i == 1) {
                              controller.handleLeadHeaderCall(
                                  phone: callItem.phoneNumber,
                                  leadId: controller.activeLeadId);
                            } else if (i == 2) {
                              ConfigurationService configurationService =
                                  ConfigurationService();
                              configurationService
                                  .openWhatsAppMessageBottomSheet(
                                      leadId: lead?.id.toString() ?? "",
                                      mobileNumber: lead?.phoneNumber ?? "",
                                      context: context);
                            }
                          },
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.zero,
                                margin: const EdgeInsets.all(3),
                                width: 33,
                                height: 33,
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    AppImages.leadHeaderImages[i],
                                    width: 17,
                                    height: 17,
                                    colorFilter: const ColorFilter.mode(
                                      AppColors.white,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    GetBuilder<LeadDetailController>(
                      id: controller.userDatailskey,
                      builder: (controller) => InkWell(
                        onTap: () {
                          controller.toggleUserDetails();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.all(3),
                          width: 33,
                          height: 33,
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              controller.showUserDetails
                                  ? AppImages.skyArrowDownWordIcon
                                  : AppImages.skyArrowForworedIcon,
                              width: 17,
                              height: 17,
                              colorFilter: const ColorFilter.mode(
                                AppColors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                10.height,
                GetBuilder<LeadDetailController>(
                  id: controller.userDatailskey,
                  builder: (controller) {
                    return controller.showUserDetails
                        ? _buildLeadDetails(context, controller, lead)
                        : const SizedBox();
                  },
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLeadHeader(BuildContext context, LeadDetailController controller,
      String leadName, String leadMobileNumber) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () =>
                  LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
              child:
                  const Icon(Icons.arrow_back_ios_new, color: AppColors.black),
            ),
            10.width,
            Text(
              'Back',
              style: AppTextStyle.smallHeader
                  .copyWith(fontSize: 20, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    leadName.capitalizeEachWord(),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    
                    maxLines: 1,
                  ),
                  Text(
                    leadMobileNumber,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            10.width,
            Container(
              height: 33,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  10.width,
                  GetBuilder<LeadDetailController>(
                    id: controller.selectStatusKey,
                    builder: (controller) {
                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.3,
                        ),
                        child: Text(
                          controller.selectedStatus.isNotEmpty
                              ? controller.selectedStatus.capitalizeEachWord()
                              : "--",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,


                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      );
                    },
                  ),
                  Material(
                    color: Colors.transparent,
                    child: PopupMenuButton<MapEntry<String, String>>(
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.white,
                      ),
                      offset: const Offset(0, 10),
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onSelected: (entry) {
                        controller.selectStatus(
                            entry.key.isNotEmpty
                                ? entry.key[0].toUpperCase() +
                                    entry.key.substring(1)
                                : entry.key,
                            entry.value);
                      },
                      itemBuilder: (context) {
                        if (controller.statusNameAndId.isEmpty) {
                          return [
                            PopupMenuItem(
                              value: null,
                              child: Text(
                                "No Status Available",  




                                style: AppTextStyle.mediumNormalText,
                              ),
                            ),
                          ];
                        }
                        return controller.statusNameAndId.entries.map((entry) {
                          return PopupMenuItem<MapEntry<String, String>>(
                            value: entry,
                            child: Text(
                              entry.key.isNotEmpty
                                  ? entry.key[0].toUpperCase() +
                                      entry.key.substring(1)
                                  : entry.key,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.skyBlueBackgroundColor),
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeadDetails(
      BuildContext context, LeadDetailController controller, dynamic lead) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContactItem(
                      context, 'Email', lead?.email?.toString() ?? "--"),
                  10.height,
                  _buildContactItem(
                      context, 'Gender', lead?.gender?.toString() ?? "--"),
                ],
              ),
            ],
          ),
        ),
        10.width,
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildContactItem(
                      context, 'Location', lead?.location?.toString() ?? "--"),
                  10.height,
                  _buildContactItem(context, 'Interested In',
                      lead?.interestedIn?.toString() ?? "--"),
                ],
              ),
            ],
          ),
        ),
        InkWell(
            onTap: () {
              controller.patchLeadHeaderDetails();
              CommonBottomSheet.show(
                isDismissible: true,
                enableDrag: false,
                body: DraggableScrollableSheet(
                  initialChildSize: 0.80,
                  minChildSize: 0.80,
                  maxChildSize: 0.80,
                  expand: false,
                  builder: (context, scrollController) {
                    return ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      child: Container(
                        color: AppColors.white,
                        child: DetailsBottomSheet(
                          controller: controller,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
            child:
                const Icon(Icons.edit, color: AppColors.lightGrey, size: 20)),
      ],
    );
  }

  Widget _buildContactItem(BuildContext context, String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.largeNormalText.copyWith(
            fontSize: 15,
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        6.height,
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.35,
          ),
          child: Text(
            value,
            style: AppTextStyle.largeNormalText.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            softWrap: false,
          ),
        ),
      ],
    );
  }
}
