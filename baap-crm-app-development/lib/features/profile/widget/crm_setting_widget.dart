import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/features/profile/controller/create_member_controller.dart';
import 'package:baap_crm_app/features/profile/controller/profile_controller.dart';
import 'package:baap_crm_app/features/profile/model/get_all_tag_model.dart';
import 'package:baap_crm_app/features/profile/widget/create_member_bottom_sheet.dart';
import 'package:baap_crm_app/features/profile/widget/update_crm_member_screen.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import 'notification_bottom_sheet_widget.dart';
import 'satus_bottom_sheet_widget.dart';
import 'source_bottom_sheet_widget.dart';

class CrmSettingWidget extends StatelessWidget {
  const CrmSettingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    final CreateMemberController createMemberController =
        Get.find<CreateMemberController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    // final GroupController groupcontroller = Get.find<GroupController>();
    // final clients = groupcontroller.groupDataResponse?.clients;
    // final validClients = (clients ?? [])
    //     .where((client) =>
    //         client != null &&
    //         client.orgnDetails != null &&
    //         client.orgnDetails!.any((org) =>
    //             org != null &&
    //             (org.orgnName != null && org.orgnName!.trim().isNotEmpty)))
    //     .toList();

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        20.height,
        Row(
          children: [
            GetBuilder<CreateMemberController>(
                id: createMemberController.checkboxKey,
                builder: (_) {
                  return Checkbox(
                    value: createMemberController.isChecked,
                    onChanged: createMemberController.toggleCheckbox,
                    checkColor: AppColors.white,
                    activeColor: AppColors.skyBlueBackgroundColor,
                    side: BorderSide(color: AppColors.skyBlueBackgroundColor),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity:
                        const VisualDensity(horizontal: -4.0, vertical: -4.0),
                  );
                }),
            10.width,
            Text(
              'Auto Create Leads On Calls',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        20.height,
        Text(
          'NOTIFICATION TEMPLATES',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        16.height,
        _buildSettingsItem('On Missed Call', _showMissedCallBottomSheet),
        10.height,
        _buildSettingsItem('On Incoming Call', _showIncomingCallBottomSheet),
        10.height,
        _buildSettingsItem('On Outgoing Call', _showOutgoingCallBottomSheet),
        26.height,
        Text(
          'CRM MASTERS',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        // Permission check for Status
        if (bottomNavController.hasPermission('S', 'create')) ...[
          16.height,
          _buildSettingsItem('Status', () {
            // controller.getAllStatus();
            CommonBottomSheet.show(
              isDismissible: false,
              enableDrag: false,
              body: DraggableScrollableSheet(
                initialChildSize: 0.95,
                minChildSize: 0.95,
                maxChildSize: 0.95,
                expand: false,
                builder: (context, scrollController) {
                  return const StatusBottomSheetWidget();
                },
              ),
            );
          }),
        ],
        if (bottomNavController.hasPermission('CT', 'create')) ...[
          10.height,
          _buildSettingsItem('Tags', () {
            CommonBottomSheet.show(
              isDismissible: false,
              enableDrag: false,
              body: DraggableScrollableSheet(
                initialChildSize: 0.95,
                minChildSize: 0.95,
                maxChildSize: 0.95,
                expand: false,
                builder: (context, scrollController) {
                  return const _TagsBottomSheetWidget();
                },
              ),
            );
          }),
        ],
        if (bottomNavController.hasPermission('SRC', 'create')) ...[
          10.height,
          _buildSettingsItem('Source', () {
            controller.getAllSouces();
            CommonBottomSheet.show(
              isDismissible: true,
              enableDrag: true,
              body: DraggableScrollableSheet(
                initialChildSize: 0.95,
                minChildSize: 0.95,
                maxChildSize: 0.95,
                expand: false,
                builder: (context, scrollController) {
                  return const SourceBottomSheetWidget();
                },
              ),
            );
          }),
        ],
        if (bottomNavController.hasPermission('CRMM', 'create')) ...[
          10.height,
          _buildSettingsItem("Create Member", () {
            createMemberController.getAllUsers();
            CommonBottomSheet.show(
              body: const CreateMemberBottomSheetWidget(),
              onClose: () {
                createMemberController.clearData();
              },
            );
          }),
        ],
        if (bottomNavController.hasPermission('CRMM', 'update')) ...[
          10.height,
          _buildSettingsItem("Update CRM Member", () {
            controller.getAllSouces();
            CommonBottomSheet.show(
              isDismissible: true,
              enableDrag: true,
              body: DraggableScrollableSheet(
                initialChildSize: 0.55,
                minChildSize: 0.55,
                maxChildSize: 0.55,
                expand: false,
                builder: (context, scrollController) {
                  return const UpdateCrmMemberScreen();
                },
              ),
            );
          }),
        ],
        10.height,
        // if (validClients.length > 1)
        _buildSettingsItem("Switch Organization", () {
          context.push(AppRouter.group);
        }),
        10.height,
        _buildSettingsItem("Log Out", () {
          controller.logout(context);
        }),
        100.height,
      ]),
    );
  }

  Widget _buildSettingsItem(String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.skyBlueBackgroundColor.withOpacity(0.2),
          borderRadius: const BorderRadius.all(Radius.circular(5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            SvgPicture.asset(
              AppImages.skyArrowForworedIcon,
              color: AppColors.skyBlueBackgroundColor,
            ),
          ],
        ),
      ),
    );
  }

  // Update these methods to properly handle the call types
  void _showMissedCallBottomSheet() {
    _showNotificationBottomSheet(
      title: 'On Missed Call',
      subtitle: 'Missed Call Notification',
    );
  }

  void _showIncomingCallBottomSheet() {
    _showNotificationBottomSheet(
      title: 'On Incoming Call',
      subtitle: 'Incoming Call Notification',
    );
  }

  void _showOutgoingCallBottomSheet() {
    _showNotificationBottomSheet(
      title: 'On Outgoing Call',
      subtitle: 'Outgoing Call Notification',
    );
  }

  void _showNotificationBottomSheet(
      {required String title, required String subtitle}) {
    final ProfileController profileController = Get.find<ProfileController>();
    profileController.selectMessage("WhatsApp Message");
    profileController.update([profileController.selectMessageKey]);

    CommonBottomSheet.show(
      body: NotificationBottomSheetWidget(
        title: title,
        subtitle: subtitle,
      ),
      onClose: () {},
    );
  }
}

class _TagsBottomSheetWidget extends StatefulWidget {
  const _TagsBottomSheetWidget();

  @override
  State<_TagsBottomSheetWidget> createState() => _TagsBottomSheetWidgetState();
}

class _TagsBottomSheetWidgetState extends State<_TagsBottomSheetWidget> {
  final TextEditingController tagController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool isAddingTag = false;
  String? tagError;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupScrollListener();
  }

  void _initializeData() {
    final ProfileController profileController = Get.find<ProfileController>();
    if (profileController.getAllResponseModel == null) {
      profileController.getAllTags();
    }
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final ProfileController profileController =
            Get.find<ProfileController>();
        profileController.loadNextTagPage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
          child: Stack(
            children: [
              // Main scrollable content
              Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: 10,
                ),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => CommonBottomSheet.hideBottomSheet(),
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: AppColors.skyBlueBackgroundColor
                                    .withOpacity(0.2),
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(5)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: SvgPicture.asset(
                                  AppImages.skyArrowDownWordIcon,
                                  color: AppColors.skyBlueBackgroundColor,
                                ),
                              ),
                            ),
                          ),
                          16.width,
                          Text(
                            'Tags',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      26.height,

                      Text(
                        'Add as many as tags you want to add against leads',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      26.height,
                      // Add tag input field with Add button
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z\s]')),
                                FilteringTextInputFormatter.deny(
                                    RegExp(r' {2,}'))
                              ],
                              controller: tagController,
                              cursorColor: AppColors.textGreyColor,
                              enabled: !isAddingTag,
                              onChanged: (value) {
                                // Clear error when user types
                                if (tagError != null) {
                                  setState(() {
                                    tagError = null;
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                suffixIcon: isAddingTag
                                    ? Container(
                                        width: 24,
                                        height: 24,
                                        padding: const EdgeInsets.all(8),
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.textGreyColor,
                                        ),
                                      )
                                    : GestureDetector(
                                        onTap: _addTag,
                                        child: const Icon(
                                          Icons.add,
                                          color: AppColors.textGreyColor,
                                        ),
                                      ),
                                hintText: 'Add Tags',
                                hintStyle:
                                    AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16,
                                  color: AppColors.textGreyColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: tagError != null
                                        ? Colors.red
                                        : AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: tagError != null
                                        ? Colors.red
                                        : AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: tagError != null
                                        ? Colors.red
                                        : AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      const BorderSide(color: Colors.red),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Error message display
                      if (tagError != null) ...[
                        8.height,
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline,
                                  color: Colors.red.shade600, size: 20),
                              8.width,
                              Expanded(
                                child: Text(
                                  tagError!,
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    color: Colors.red.shade700,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      16.height,
                      GetBuilder<ProfileController>(
                        id: profileController.tagsId,
                        builder: (controller) {
                          if (controller.tagLoading &&
                              (controller.getAllResponseModel == null ||
                                  controller.tagsList.isEmpty)) {
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                child: CircularProgressIndicator(
                                  color: AppColors.skyBlueBackgroundColor,
                                ),
                              ),
                            );
                          }

                          if (controller.getAllResponseModel == null) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: DataNotFoundWidget(),
                              ),
                            );
                          }

                          if (controller.tagsList.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: DataNotFoundWidget(),
                              ),
                            );
                          }

                          return Column(
                            children: [
                              ...controller.tagsList.map((Tag tag) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: _buildTagItem(
                                    tag.name!.capitalizeEachWord(),
                                    onDeleteTap: tag.tagId != null
                                        ? () async {
                                            final shouldDelete =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: Text(
                                                  'Delete Tag',
                                                  style: AppTextStyle
                                                      .largeHeader
                                                      .copyWith(),
                                                ),
                                                content: Text(
                                                  'Are you sure you want to delete ${tag.name} tag?',
                                                  style: AppTextStyle
                                                      .mediumNormalText
                                                      .copyWith(
                                                          color: AppColors
                                                              .greyTextColor),
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(false),
                                                    child: Text(
                                                      'Cancel',
                                                      style: AppTextStyle
                                                          .mediumNormalText
                                                          .copyWith(),
                                                    ),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(true),
                                                    child: Text(
                                                      'Delete',
                                                      style: AppTextStyle
                                                          .mediumNormalText
                                                          .copyWith(
                                                              color: AppColors
                                                                  .skyBlueBackgroundColor),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (shouldDelete == true) {
                                              bool success = await controller
                                                  .deleteTags(tag.tagId!);

                                              if (success) {
                                                controller.getAllTags();
                                                ToastServices.success("Success",
                                                    "Tag deleted successfully");
                                              } else {
                                                ToastServices.error("Error",
                                                    "Failed to delete tag");
                                              }
                                            }
                                          }
                                        : null,
                                  ),
                                );
                              }).toList(),
                              if (controller.tagLoading &&
                                  controller.tagsList.isNotEmpty) ...[
                                16.height,
                                Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              GetBuilder<ProfileController>(
                id: ProfileController.tagDeleteKey,
                builder: (controller) {
                  if (controller.isTagError) {
                    return Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        margin: const EdgeInsets.all(8.0),
                        constraints: const BoxConstraints(
                          maxHeight: 120,
                        ),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.redColorDark.withOpacity(0.1),
                          border: Border.all(color: AppColors.redColorDark),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Text(
                                  controller.tagErrorMessage,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 16,
                                    color: AppColors.redColorDark,
                                  ),
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                controller.hideTagError();
                              },
                              child: const Icon(
                                Icons.close,
                                color: AppColors.redColorDark,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addTag() async {
    final ProfileController controller = Get.find<ProfileController>();

    // Clear previous error
    setState(() {
      tagError = null;
    });

    // Validation
    if (tagController.text.trim().isEmpty) {
      setState(() {
        tagError = "Please enter a tag name";
      });
      return;
    }

    if (tagController.text.trim().length < 2) {
      setState(() {
        tagError = "Tag name must be at least 2 characters long";
      });
      return;
    }

    // Check for duplicate tag names
    if (controller.tagsList.isNotEmpty) {
      final existingNames = controller.tagsList
          .map((tag) => tag.name?.toLowerCase().trim())
          .toList();

      if (existingNames.contains(tagController.text.toLowerCase().trim())) {
        setState(() {
          tagError = "Tag with this name already exists";
        });
        return;
      }
    }

    // Start loading
    setState(() {
      isAddingTag = true;
    });

    try {
      bool success = await controller.createTag(tagController.text.trim());

      if (success) {
        ToastServices.success("Success", 'Tag added successfully');
        tagController.clear();
        controller.getAllTags();
      } else {
        setState(() {
          tagError = "Failed to add tag. Please try again.";
        });
      }
    } catch (e) {
      setState(() {
        tagError = "An error occurred. Please try again.";
      });
    } finally {
      setState(() {
        isAddingTag = false;
      });
    }
  }

  Widget _buildTagItem(String label,
      {VoidCallback? onDeleteTap, bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor,
        borderRadius: BorderRadius.circular(5),
        border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          if (onDeleteTap != null)
            GestureDetector(
              onTap: onDeleteTap,
              child: const Icon(
                Icons.delete_outline,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    tagController.dispose();
    super.dispose();
  }
}
