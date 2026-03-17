// Fixed Status Bottom Sheet Widget
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/profile_controller.dart';

class StatusBottomSheetWidget extends StatefulWidget {
  const StatusBottomSheetWidget({super.key});

  @override
  State<StatusBottomSheetWidget> createState() =>
      StatusBottomSheetWidgetState();
}

class StatusBottomSheetWidgetState extends State<StatusBottomSheetWidget> {
  final TextEditingController statusController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool isAddingStatus = false;
  String? statusError;
  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupScrollListener();
  }

  void _initializeData() {
    final ProfileController profileController = Get.find<ProfileController>();
    if (profileController.getAllStatusModel == null) {
      profileController.getAllStatus();
    }
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final ProfileController profileController =
            Get.find<ProfileController>();
        profileController.loadNextStatusPage();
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
              Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 20, bottom: 20),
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
                            'Status',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      26.height,
                      Text(
                        'Lead Status',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      8.height,
                      Text(
                        'You can define custom status for your leads',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      26.height,
                      // Add status input field with Add button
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
                              controller: statusController,
                              cursorColor: AppColors.textGreyColor,
                              onChanged: (value) {
                                // Clear error when user types
                                if (statusError != null) {
                                  setState(() {
                                    statusError = null;
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                suffixIcon: isAddingStatus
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
                                        onTap: _addStatus,
                                        child: const Icon(
                                          Icons.add,
                                          color: AppColors.textGreyColor,
                                        ),
                                      ),
                                hintText: 'Add Status',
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
                                    color: statusError != null
                                        ? Colors.red
                                        : AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: statusError != null
                                        ? Colors.red
                                        : AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: statusError != null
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
                      if (statusError != null) ...[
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
                                  statusError!,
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
                        id: profileController.statusWidgetKey,
                        builder: (controller) {
                          if (controller.isLoading &&
                              (controller.getAllStatusModel == null ||
                                  controller.getAllStatusModel!.statuses ==
                                      null ||
                                  controller
                                      .getAllStatusModel!.statuses!.isEmpty)) {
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

                          // Check if data is null
                          if (controller.getAllStatusModel == null) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Text('No statuses available'),
                              ),
                            );
                          }

                          // Check if statuses list is null or empty
                          if (controller.getAllStatusModel!.statuses == null ||
                              controller.getAllStatusModel!.statuses!.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: DataNotFoundWidget(),
                              ),
                            );
                          }

                          // Display the statuses
                          return Column(
                            children: [
                              ...controller.getAllStatusModel!.statuses!
                                  .map((status) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: _buildStatusItem(
                                    status.name ?? 'Unknown',
                                    onDeleteTap: status.statusId != null
                                        ? () async {
                                            final shouldDelete =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: Text(
                                                  'Delete Status',
                                                  style: AppTextStyle
                                                      .largeHeader
                                                      .copyWith(),
                                                ),
                                                content: Text(
                                                  'Are you sure you want to delete ${status.name} status?',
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

                                            if (shouldDelete == true &&
                                                status.name
                                                        .toString()
                                                        .toLowerCase() !=
                                                    "new") {
                                              bool success =
                                                  await controller.deleteStatus(
                                                      status.statusId!);

                                              if (success) {
                                                ToastServices.success("Success",
                                                    "Status deleted successfully");
                                              } else {
                                                ToastServices.error("Error",
                                                    "Failed to delete status");
                                              }
                                            }
                                          }
                                        : null,
                                  ),
                                );
                              }).toList(),

                              // Show loading indicator for pagination
                              if (controller.isLoading &&
                                  controller.getAllStatusModel!.statuses!
                                      .isNotEmpty) ...[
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
                id: ProfileController.statusDeleteErrorKey,
                builder: (controller) {
                  if (controller.isStatusError) {
                    return Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          constraints: const BoxConstraints(
                            maxHeight: 120,
                          ),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 240, 213, 215),
                            border: Border.all(color: AppColors.redColorDark),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Text(
                                    controller.setStatusError,
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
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
                                  controller.hideStatusError();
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

  Future<void> _addStatus() async {
    final ProfileController controller = Get.find<ProfileController>();

    // Clear previous error
    setState(() {
      statusError = null;
    });

    // Validation
    if (statusController.text.trim().isEmpty) {
      setState(() {
        statusError = "Please enter a status name";
      });
      return;
    }

    if (statusController.text.trim().length < 2) {
      setState(() {
        statusError = "Status name must be at least 2 characters long";
      });
      return;
    }

    // Check for duplicate status names
    if (controller.getAllStatusModel?.statuses != null) {
      final existingNames = controller.getAllStatusModel!.statuses!
          .map((s) => s.name?.toLowerCase().trim())
          .toList();

      if (existingNames.contains(statusController.text.toLowerCase().trim())) {
        setState(() {
          statusError = "Status with this name already exists";
        });
        return;
      }
    }

    // Start loading
    setState(() {
      isAddingStatus = true;
    });

    try {
      bool success = await controller.addStatus(statusController.text.trim());

      if (success) {
        ToastServices.success("Success", 'Status added successfully');
        statusController.clear();
        controller.getAllStatus();
      } else {
        setState(() {
          statusError = "Failed to add status. Please try again.";
        });
      }
    } catch (e) {
      setState(() {
        statusError = "An error occurred. Please try again.";
      });
    } finally {
      setState(() {
        isAddingStatus = false;
      });
    }
  }

  Widget _buildStatusItem(String label, {VoidCallback? onDeleteTap}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label.capitalizeEachWord(),
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          if (onDeleteTap != null &&
              label.toLowerCase() !=
                  "new") // Don't show delete for "new" status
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
    statusController.dispose();
    super.dispose();
  }
}
