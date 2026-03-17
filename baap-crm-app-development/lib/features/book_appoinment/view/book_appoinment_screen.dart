import 'package:baap_crm_app/features/book_appoinment/widget/no_emoji_no_space_formater.dart';
import 'package:baap_crm_app/features/book_appoinment/widget/title_text_form_filed.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart' as getUtils;
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/hc_app_bar_widget.dart';
import '../../../utils/widgets/task_enhanced_drodown.dart';
import '../../task/controller/task_create_controller.dart';
import '../controller/book_appoinment_controller.dart';
import '../widget/agenda_widget.dart';
import '../widget/calendar_widget.dart';

class BookAppoinmentScreen extends StatefulWidget {
  final Map<String, dynamic>? appointmentData;
  const BookAppoinmentScreen({
    super.key,
    this.appointmentData,
  });

  @override
  State<BookAppoinmentScreen> createState() => _BookAppoinmentScreenState();
}

class _BookAppoinmentScreenState extends State<BookAppoinmentScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final RxBool _submitted = false.obs;

  @override
  void initState() {
    super.initState();
    // Get the controller and ensure all data is cleared when screen opens
    final controller = Get.find<BookAppoinmentController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _formKey.currentState?.reset(); // Reset form validation state
      _submitted.value = false; // Reset submission state
      controller
          .initializeController(); // This will clear all data (make method public)
    });
    controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    final controller = Get.find<BookAppoinmentController>();
    controller.removeListener(_onControllerUpdate);
    controller.meetingInfoController.clear();
    super.dispose();
  }

  void _onControllerUpdate() {
    // If all values are reset, also reset the form and submit state
    final controller = Get.find<BookAppoinmentController>();
    if (controller.selectedUserId.isEmpty &&
        controller.selectedLocation.isEmpty &&
        controller.selectedDuration.isEmpty &&
        controller.selectedPriority.isEmpty &&
        controller.meetingInfoController.text.isEmpty &&
        controller.agendaItems.isEmpty) {
      _formKey.currentState?.reset();
      _submitted.value = false;
      setState(() {}); // Force UI update
    }
  }

  @override
  Widget build(BuildContext context) {
    final BookAppoinmentController controller =
        Get.find<BookAppoinmentController>();
    final TaskCreateController taskCreateController =
        Get.find<TaskCreateController>();

    return Scaffold(
      backgroundColor: AppColors.skyBlueBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.height,
                    HcNormalAppbarWidget(
                      title: 'Create New Appointment',
                      textColor: AppColors.white,
                    ),
                    10.height,
                    Text(
                      'Fill in the details to create a new Appointment',
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 25),
                    child: Obx(() => Form(
                          key: _formKey,
                          autovalidateMode: _submitted.value
                              ? AutovalidateMode.always
                              : AutovalidateMode.disabled,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(
                                icon: Icons.person_add,
                                title: "Select Team Member",
                                subtitle:
                                    "Choose who you want to schedule a meeting with",
                              ),
                              _buildUserSelectionSection(
                                  controller, taskCreateController),
                              25.height,
                              GetBuilder<BookAppoinmentController>(
                                id: BookAppoinmentController.userSelectionKey,
                                builder: (_) {
                                  if (controller.selectedUserId.isEmpty) {
                                    return _buildPlaceholderSection(
                                      icon: Icons.calendar_today,
                                      title: "Select Date & Time",
                                      subtitle:
                                          "Please select a team member first to view their availability",
                                    );
                                  }
                                  return Column(
                                    children: [
                                      _buildSectionHeader(
                                        icon: Icons.calendar_today,
                                        title: "Select Date & Time",
                                        subtitle:
                                            "Choose your preferred date and time slot for ${controller.selectedUserName}",
                                      ),
                                      _buildCalendarSection(controller),
                                    ],
                                  );
                                },
                              ),
                              25.height,
                              GetBuilder<BookAppoinmentController>(
                                id: BookAppoinmentController.userSelectionKey,
                                builder: (_) {
                                  if (controller.selectedUserId.isEmpty) {
                                    return _buildPlaceholderSection(
                                      icon: Icons.settings,
                                      title: "Meeting Configuration",
                                      subtitle:
                                          "Set location, duration, and priority",
                                    );
                                  }
                                  return Column(
                                    children: [
                                      _buildSectionHeader(
                                        icon: Icons.settings,
                                        title: "Meeting Configuration",
                                        subtitle:
                                            "Set location, duration, and priority",
                                      ),
                                      _buildDropdownSection(
                                          controller, context),
                                    ],
                                  );
                                },
                              ),
                              25.height,
                              GetBuilder<BookAppoinmentController>(
                                id: BookAppoinmentController.userSelectionKey,
                                builder: (_) {
                                  if (controller.selectedUserId.isEmpty) {
                                    return _buildPlaceholderSection(
                                      icon: Icons.description,
                                      title: "Meeting Information",
                                      subtitle:
                                          "Provide details about the meeting",
                                    );
                                  }
                                  return Column(
                                    children: [
                                      _buildSectionHeader(
                                        icon: Icons.description,
                                        title: "Meeting Information",
                                        subtitle:
                                            "Provide details about the meeting with ${controller.selectedUserName}",
                                      ),
                                      _buildMeetingInfoSection(
                                          controller, context),
                                    ],
                                  );
                                },
                              ),
                              25.height,
                              GetBuilder<BookAppoinmentController>(
                                id: BookAppoinmentController.userSelectionKey,
                                builder: (_) {
                                  if (controller.selectedUserId.isEmpty) {
                                    return _buildPlaceholderSection(
                                      icon: Icons.assignment,
                                      title: "Meeting Agenda",
                                      subtitle:
                                          "Add agenda items for the meeting",
                                    );
                                  }
                                  return Column(
                                    children: [
                                      _buildSectionHeader(
                                        icon: Icons.assignment,
                                        title: "Meeting Agenda",
                                        subtitle:
                                            "Add agenda items for the meeting",
                                      ),
                                      const AgendaWidget(),
                                    ],
                                  );
                                },
                              ),
                              30.height,
                              GetBuilder<BookAppoinmentController>(
                                id: BookAppoinmentController.userSelectionKey,
                                builder: (_) {
                                  if (controller.selectedUserId.isEmpty) {
                                    return _buildDisabledScheduleButton();
                                  }
                                  // Schedule button with validation
                                  return _buildScheduleButtonWithValidation(
                                      controller,
                                      context,
                                      _formKey,
                                      _submitted);
                                },
                              ),
                              30.height,
                            ],
                          ),
                        )),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.selectedBtnColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: AppColors.skyBlueBackgroundColor,
            ),
          ),
          15.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle.mediumHeader.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black),
                ),
                2.height,
                Text(
                  subtitle,
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.backgroundColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserSelectionSection(BookAppoinmentController controller,
      TaskCreateController taskCreateController) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      child: TaskEnhancedDropdownSectionWidget(
        label: "Schedule Meeting With",
        icon: Icons.person_search,
        child: GetBuilder<TaskCreateController>(
          id: taskCreateController.assigneeSection,
          builder: (taskController) {
            if (taskController.isLoadingUsers) {
              return const TaskLoadingDropdownWidget();
            }
            return TaskEnhancedDropdownWidget(
              allowCustomInput: true,
              enableSearch: true,
              onCustomInputSelected: (customInput) {
                // Connect to controller's custom input handler
                controller.handleCustomInputSelected(customInput);
              },
              hint: "Search and select team member",
              items: controller.crmMemberNames,
              selectedValue: taskCreateController.currentSelectedAssignee,
              onChanged: (value) {
                if (value != null) {
                  // taskCreateController.selectEmailName(value);
                  controller.selectCrmMember(value: value);
                  final selectedId = controller.selectedCrmMemberId;
                  if (selectedId!.isNotEmpty) {
                    controller.onUserSelected(value, selectedId);
                  }
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a team member';
                }
                return null;
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlaceholderSection({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          _buildSectionHeader(
            icon: icon,
            title: title,
            subtitle: subtitle,
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                12.height,
                Text(
                  "Complete previous steps first",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                4.height,
                Text(
                  "This section will be enabled after selecting a team member",
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSection(BookAppoinmentController controller) {
    return Container(
      decoration: const BoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarWidget(
            fullName: controller.selectedUserName,
            userId: controller.selectedUserId,
          ),
          if (controller.hasTimeSlotError) ...[
            15.height,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.redColorDark.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.redColorDark,
                    size: 18,
                  ),
                  10.width,
                  Expanded(
                    child: Text(
                      controller.timeSlotErrorMessage,
                      style: const TextStyle(
                        color: AppColors.redColorDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDropdownSection(
      BookAppoinmentController controller, BuildContext context) {
    return getUtils.GetBuilder<BookAppoinmentController>(
      id: BookAppoinmentController.updateDropDown,
      builder: (controller) {
        return Container(
          decoration: const BoxDecoration(),
          child: Column(
            children: [
              TaskEnhancedDropdownSectionWidget(
                label: "Location",
                icon: Icons.location_on,
                child: GetBuilder<BookAppoinmentController>(
                  builder: (controller) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TaskEnhancedDropdownWidget(
                          isSearchField: false,
                          hint: "Select Location",
                          items: controller.locationItems,
                          selectedValue: controller.selectedLocation,
                          onChanged: controller.updateLocation,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select Location';
                            }
                            return null;
                          },
                        ),
                        // Add error display for location
                        if (controller.hasLocationError)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                            child: Text(
                              controller.locationErrorMessage,
                              style: const TextStyle(
                                color: AppColors.redColorDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),

              // Meeting Link Field - Show only when Online or Remote is selected
              GetBuilder<BookAppoinmentController>(
                id: BookAppoinmentController.updateDropDown,
                builder: (controller) {
                  if (controller.selectedLocation == "Online" ||
                      controller.selectedLocation == "Remote") {
                    return Column(
                      children: [
                        20.height,
                        TaskEnhancedDropdownSectionWidget(
                          label: "Meeting Link",
                          icon: Icons.link,
                          child: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: controller.meetingLinkController,
                            builder: (context, value, child) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TitleTextFormField(
                                    usertextStyle: AppTextStyle.mediumNormalText
                                        .copyWith(color: AppColors.black),
                                    filled: true,
                                    filledColor: AppColors.white,
                                    title: "",
                                    hintText:
                                        "Enter meeting link (e.g., https://meet.google.com/xyz-abc-def)",
                                    controller:
                                        controller.meetingLinkController,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.black,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.black,
                                      ),
                                    ),
                                    hintTextColor: AppColors.greyTextColor,
                                    contentPadding: const EdgeInsets.all(15),
                                    maxLines: 1,
                                    keyboardType: TextInputType.url,
                                    validator: (value) {
                                      if ((controller.selectedLocation ==
                                                  "Online" ||
                                              controller.selectedLocation ==
                                                  "Remote") &&
                                          (value == null ||
                                              value.trim().isEmpty)) {
                                        return 'Please enter meeting link for ${controller.selectedLocation.toLowerCase()} meeting';
                                      }
                                      if (value != null && value.isNotEmpty) {
                                        // Basic URL validation
                                        if (!value.startsWith('http://') &&
                                            !value.startsWith('https://')) {
                                          return 'Please enter a valid URL (must start with http:// or https://)';
                                        }
                                      }
                                      return null;
                                    },
                                  ),
                                  if (controller.hasMeetingLinkError)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 8.0, top: 4.0),
                                      child: Text(
                                        controller.meetingLinkErrorMessage,
                                        style: const TextStyle(
                                          color: AppColors.redColorDark,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              20.height,
              TaskEnhancedDropdownSectionWidget(
                label: "Meeting Duration",
                icon: Icons.schedule,
                child: GetBuilder<BookAppoinmentController>(
                  builder: (controller) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TaskEnhancedDropdownWidget(
                          isSearchField: false,
                          hint: "Select Duration",
                          items: controller.durationItems,
                          selectedValue: controller.selectedDuration,
                          onChanged: controller.updateDuration,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select duration';
                            }
                            return null;
                          },
                        ),
                        if (controller.hasDurationError)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                            child: Text(
                              controller.durationErrorMessage,
                              style: const TextStyle(
                                color: AppColors.redColorDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              20.height,
              TaskEnhancedDropdownSectionWidget(
                label: "Priority",
                icon: Icons.priority_high,
                child: GetBuilder<BookAppoinmentController>(
                  builder: (controller) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TaskEnhancedDropdownWidget(
                          isSearchField: false,
                          hint: "Select Priority",
                          items: controller.priorityItems,
                          selectedValue: controller.selectedPriority,
                          onChanged: controller.updatePriority,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select priority';
                            }
                            return null;
                          },
                        ),
                        // Add error display for priority
                        if (controller.hasPriorityError)
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                            child: Text(
                              controller.priorityErrorMessage,
                              style: const TextStyle(
                                color: AppColors.redColorDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMeetingInfoSection(
      BookAppoinmentController controller, BuildContext context) {
    return Container(
      decoration: const BoxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller.meetingInfoController,
            builder: (context, value, child) {
              return TitleTextFormField(
                usertextStyle: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.black),
                filled: true,
                filledColor: AppColors.white,
                title: "",
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a message";
                  }
                  return null;
                },
                hintText:
                    "Meeting with ${controller.selectedUserName} about...",
                controller: controller.meetingInfoController,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.black,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.black,
                  ),
                ),
                hintTextColor: AppColors.greyTextColor,
                contentPadding: const EdgeInsets.all(15),
                maxLines: 4,
                inputFormatters: [
                  NoEmojiNoSpaceFormatter(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDisabledScheduleButton() {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade300,
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              color: Colors.grey.shade500,
              size: 22,
            ),
            10.width,
            Text(
              "Complete All Steps to Schedule",
              style: AppTextStyle.mediumHeader.copyWith(
                color: Colors.grey.shade500,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleButtonWithValidation(BookAppoinmentController controller,
      BuildContext context, GlobalKey<FormState> formKey, RxBool submitted) {
    return getUtils.GetBuilder<BookAppoinmentController>(
      id: BookAppoinmentController.scheduleButtonKey,
      builder: (controller) => Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: controller.isSchedulingAppointment
                ? [
                    AppColors.skyBlueBackgroundColor.withOpacity(0.6),
                    AppColors.skyBlueBackgroundColor.withOpacity(0.6),
                  ]
                : [
                    AppColors.skyBlueBackgroundColor,
                    AppColors.skyBlueBackgroundColor.withOpacity(0.8),
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: controller.isSchedulingAppointment
                ? null
                : () async {
                    submitted.value = true;
                    if (formKey.currentState?.validate() ?? false) {
                      await controller.scheduleAppointment(context);
                      // If successful, reset the form and submitted state
                      if (!controller.isSchedulingAppointment) {
                        formKey.currentState?.reset();
                        submitted.value = false;
                      }
                    }
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Center(
                child: controller.isSchedulingAppointment
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.white,
                              ),
                            ),
                          ),
                          15.width,
                          Text(
                            "Scheduling Appointment...",
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            color: AppColors.white,
                            size: 22,
                          ),
                          10.width,
                          Text(
                            "Book Appointment with ${controller.selectedUserName}",
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
