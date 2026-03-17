import 'package:baap_crm_app/features/home/widget/call_count_widget.dart';
import 'package:baap_crm_app/features/home/widget/header_widget.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/table_date_widget.dart/table_date_range_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../lead/widget/data_not_found_widget.dart';
import '../../profile/controller/theme_controller.dart';
import '../controller/appointment_controller.dart';
import '../model/get_appoiment_by_user_is_model.dart';
import '../widget/appointment_shimmer.dart';
import '../widget/meeting_card_widget.dart';

class GetAllAppoinmentScreen extends StatelessWidget with ExitAppMixin {
  const GetAllAppoinmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final GetAllAppoinmentController controller =
        Get.find<GetAllAppoinmentController>();
         late ThemeController themeController;
    themeController = Get.find<ThemeController>();

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;

        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
        top: false,
        bottom: true,
        left: true,
        right: true,
        child: Scaffold(
          key: scaffoldKey,
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // FIXED HEADER
                  GetBuilder<ThemeController>(
                    id: themeController.themeId,
                    builder: (themeController) => Container(
                    color: AppColors.skyBlueBackgroundColor,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        const HeaderWidget(
                          title: "My Appointments",
                        ),
                        20.height,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GetBuilder<GetAllAppoinmentController>(
                            id: controller.appoinmentCountKey,
                            builder: (controller) {
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: [
                                    CallCountWidget(
                                      type: "Today",
                                      count: controller.getAppointmentCount
                                              ?.data?.today ??
                                          0,
                                    ),
                                    CallCountWidget(
                                      type: "Tomorrow",
                                      count: controller.getAppointmentCount
                                              ?.data?.tomorrow ??
                                          0,
                                    ),
                                    CallCountWidget(
                                      type: "Upcoming",
                                      count: controller.getAppointmentCount
                                              ?.data?.upcomingWeek ??
                                          0,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                  // SCROLLABLE CONTENT
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GetBuilder<GetAllAppoinmentController>(
                                  id: GetAllAppoinmentController.appoinmentList,
                                  builder: (controller) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.greyTextColor
                                              .withOpacity(0.2),
                                        ),
                                      ),
                                      child: PopupMenuButton<String>(
                                        onSelected: (String value) async {
                                          await controller
                                              .onFilterSelected(value);
                                        },
                                        itemBuilder: (BuildContext context) {
                                          return controller.filterOptions
                                              .map((String option) {
                                            return PopupMenuItem<String>(
                                              value: option,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      option,
                                                      style: AppTextStyle
                                                          .mediumHeader
                                                          .copyWith(
                                                        color: AppColors
                                                            .backgroundColor,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                  if (controller
                                                          .selectedFilter ==
                                                      option)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 8.0),
                                                      child: Icon(
                                                        Icons.check,
                                                        color: AppColors
                                                            .skyBlueBackgroundColor,
                                                        size: 16,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            );
                                          }).toList();
                                        },
                                        color: AppColors.white,
                                        offset: const Offset(0, 40),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        elevation: 8,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                controller.selectedFilter,
                                                style: AppTextStyle.mediumHeader
                                                    .copyWith(
                                                  color:
                                                      AppColors.backgroundColor,
                                                  fontSize: 15,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            8.width,
                                            controller.isLoadingAppoinment
                                                ? SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                              Color>(
                                                        AppColors
                                                            .skyBlueBackgroundColor,
                                                      ),
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.arrow_drop_down,
                                                    color: AppColors
                                                        .backgroundColor,
                                                    size: 20,
                                                  ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundColor
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          LocalStorageKeyStrings
                                              .appNavKey.currentContext
                                              ?.push(AppRouter
                                                  .bookAppoinmentScreen);
                                        },
                                        child: const Icon(
                                          Icons.add,
                                          color: AppColors.backgroundColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                12.width,
                                InkWell(
                                  onTap: () {
                                    ShowCalenderRageSheet
                                        .showCalenderRangeBottomSheet(
                                      startDate: null,
                                      endDate: null,
                                      onDateRangeSelected:
                                          (startDate, endDate) {
                                        LoggerService.log(
                                            'Selected date range: ${startDate.toString()} to ${endDate.toString()}');
                                      },
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.skyBlueBackgroundColor
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          AppImages.calendarIcon,
                                          color: AppColors.backgroundColor,
                                        )
                                      ],
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          GetBuilder<GetAllAppoinmentController>(
                            id: GetAllAppoinmentController.appoinmentList,
                            builder: (controller) {
                              if (controller.isLoadingAppoinment) {
                                return const SizedBox(
                                  height: 400,
                                  child: AppointmentShimmerLoader(),
                                );
                              }

                              if (controller.appointmentCount == 0) {
                                return const Center(
                                    child: DataNotFoundWidget());
                              }

                              return RefreshIndicator(
                                color: AppColors.skyBlueBackgroundColor,
                                onRefresh: () async {
                                  await controller.refreshCurrentFilter();
                                },
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount: controller.appointmentCount,
                                  itemBuilder: (context, index) {
                                    final appointment =
                                        controller.getAppointmentAt(index);

                                    if (appointment == null) {
                                      return const SizedBox.shrink();
                                    }

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16),
                                      child: GestureDetector(
                                        onTap: () =>
                                            controller.toggleCard(index),
                                        child: MeetingCardWidget(
                                          index: index,
                                          name:
                                              _getAppointmentName(appointment),
                                          date: DateTimeConversion
                                              .formatDateStringProfile(
                                                  appointment.date
                                                          ?.toLocal()
                                                          .toString() ??
                                                      ""),
                                          time: appointment.time?.toString() ??
                                              "",
                                          duration: appointment.duration
                                                  ?.toString() ??
                                              "0",
                                          meetingLink: appointment.meetingLink,
                                          priority: appointment.priority
                                                  ?.toString() ??
                                              "Normal",
                                          titleColor:
                                              controller.getTitleColor(index),
                                          subColor:
                                              controller.getSubColor(index),
                                          buttonColor:
                                              controller.getButtonColor(index),
                                          location: appointment.locationName
                                                  ?.toString() ??
                                              "No Location",
                                          status:
                                              appointment.status?.toString() ??
                                                  "Pending",
                                          cardColor:
                                              controller.getCardColor(index),
                                          participants: [
                                            {
                                              "userName":
                                                  "${appointment.loggedinUser?.firstName ?? "--"} ${appointment.loggedinUser?.lastName ?? ""}",
                                              "userImage": appointment
                                                      .loggedinUser
                                                      ?.profileImage ??
                                                  "",
                                            },
                                            {
                                              "userName":
                                                  "${appointment.targetUser?.firstName ?? "--"} ${appointment.targetUser?.lastName ?? ""}",
                                              "userImage": appointment
                                                      .targetUser
                                                      ?.profileImage ??
                                                  "",
                                            },
                                          ],
                                          alwaysExpanded:
                                              controller.isCardExpanded(index),
                                          isExpanded:
                                              controller.isCardExpanded(index),
                                          targetUserId:
                                              appointment.targetUser?.id ?? "",
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          // Add bottom padding to prevent content from hiding behind nav bar
                          80.height,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // Background image - positioned behind everything
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  AppImages.skyBlueBackgroundImage,
                  width: MediaQuery.of(context).size.width,
                  fit: BoxFit.fitWidth,
                ),
              ),
              // Bottom navigation - this will overlap the background image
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
    );
  }

  String _getAppointmentName(Datum appointment) {
    if (appointment.targetUser?.firstName != null ||
        appointment.targetUser?.lastName != null) {
      return "${appointment.targetUser?.firstName ?? ""} ${appointment.targetUser?.lastName ?? ""}"
          .trim();
    }
    return appointment.assignToExternal ?? "No Name";
  }
}
