import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/profile_controller.dart';

class SourceBottomSheetWidget extends StatefulWidget {
  const SourceBottomSheetWidget({super.key});

  @override
  State<SourceBottomSheetWidget> createState() =>
      SourceBottomSheetWidgetState();
}

class SourceBottomSheetWidgetState extends State<SourceBottomSheetWidget> {
  bool isAddingSource = false;
  String? sourceError;

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();

    return Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: GetBuilder<ProfileController>(
                  id: controller.sourceKey,
                  builder: (controller) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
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
                          10.width,
                          Text(
                            "Manage Sources",
                            style: AppTextStyle.mediumHeader.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      8.height,
                      Text(
                        'You can define custom sources for your leads',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      20.height,
                      SizedBox(
                        height: 50,
                        child: TextFormField(
                          controller: controller.sourceController,
                          enabled: !isAddingSource,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z\s]')),
                            FilteringTextInputFormatter.deny(RegExp(r' {2,}'))
                          ],
                          onChanged: (value) {
                            if (sourceError != null) {
                              setState(() {
                                sourceError = null;
                              });
                            }
                          },
                          decoration: InputDecoration(
                            suffixIcon: isAddingSource
                                ? Container(
                                    width: 24,
                                    height: 24,
                                    padding: const EdgeInsets.all(8),
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.lightGrey,
                                    ),
                                  )
                                : InkWell(
                                    onTap: _addSource,
                                    child: const Icon(
                                      Icons.add,
                                      color: AppColors.lightGrey,
                                    ),
                                  ),
                            hintText: 'Enter new source',
                            hintStyle: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              color: AppColors.textGreyColor,
                              fontWeight: FontWeight.w600,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: sourceError != null
                                    ? Colors.red
                                    : AppColors.skyBlueBackgroundColor,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: sourceError != null
                                    ? Colors.red
                                    : AppColors.skyBlueBackgroundColor,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: sourceError != null
                                    ? Colors.red
                                    : AppColors.skyBlueBackgroundColor,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.red),
                            ),
                          ),
                        ),
                      ),
                      // Error message display
                      if (sourceError != null) ...[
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
                                  sourceError!,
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
                      20.height,
                      controller.sourceList.isEmpty
                          ? const Center(child: Text("No sources added yet."))
                          : Wrap(
                              spacing: 8,
                              children: List.generate(
                                controller.sourceList.length,
                                (index) => _buildSourceItem(
                                  controller.sourceList[index],
                                  isSelected: false,
                                  onDeleteTap: () async {
                                    final shouldDelete = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text(
                                          'Delete Source',
                                          style: AppTextStyle.largeHeader
                                              .copyWith(),
                                        ),
                                        content: Text(
                                          'Are you sure you want to delete ${controller.sourceList[index]} source?',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                                  color:
                                                      AppColors.greyTextColor),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context)
                                                    .pop(false),
                                            child: Text('Cancel',
                                                style: AppTextStyle
                                                    .mediumNormalText
                                                    .copyWith()),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              controller.deleteSource(
                                                  sourceUrl: controller
                                                      .sourceNameAndId[
                                                          controller.sourceList[
                                                              index]]
                                                      .toString());
                                              Navigator.of(context).pop(false);
                                            },
                                            child: Text('Delete',
                                                style: AppTextStyle
                                                    .mediumNormalText
                                                    .copyWith(
                                                        color: AppColors
                                                            .loginButtonColor)),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (shouldDelete == true) {
                                      try {
                                        controller.sourceList.removeAt(index);
                                        controller
                                            .update([controller.sourceKey]);

                                        ToastServices.success("Success",
                                            "Source deleted successfully");
                                      } catch (e) {
                                        ToastServices.error(
                                            "Error", "Failed to delete source");
                                      }
                                    }
                                  },
                                ),
                              ),
                            ),
                      40.height,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        GetBuilder<ProfileController>(
          id: ProfileController.sourceErrorKey,
          builder: (controller) {
            if (controller.isSourceError) {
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
                      color: AppColors.redColorDark.withOpacity(0.1),
                      border: Border.all(color: AppColors.redColorDark),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              controller.sourceErrorMessage,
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
                            controller.hideSourceError();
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
    );
  }

  Future<void> _addSource() async {
    final ProfileController controller = Get.find<ProfileController>();

    setState(() {
      sourceError = null;
    });
    String sourceValue = controller.sourceController.text.trim();

    if (sourceValue.isEmpty) {
      setState(() {
        sourceError = "Please enter a source name";
      });
      return;
    }

    if (sourceValue.length < 2) {
      setState(() {
        sourceError = "Source name must be at least 2 characters long";
      });
      return;
    }

    if (sourceValue.length > 50) {
      setState(() {
        sourceError = "Source name cannot exceed 50 characters";
      });
      return;
    }

    // Check for special characters (allow only alphanumeric, spaces, hyphens, underscores, and dots)
    if (!RegExp(r'^[a-zA-Z0-9\s\-_.]+$').hasMatch(sourceValue)) {
      setState(() {
        sourceError =
            "Source name can only contain letters, numbers, spaces, hyphens, underscores, and dots";
      });
      return;
    }
    final existingNames =
        controller.sourceList.map((s) => s.toLowerCase().trim()).toList();
    if (existingNames.contains(sourceValue.toLowerCase())) {
      setState(() {
        sourceError = "Source with this name already exists";
      });
      return;
    }

    setState(() {
      isAddingSource = true;
    });

    try {
      await controller.createSource();

      // If createSource() doesn't handle validation internally, you might need to check the result
      // bool success = await controller.createSource();
      // if (!success) {
      //   throw Exception('Failed to create source');
      // }

      // Clear the text field after successful creation
      controller.sourceController.clear();

      ToastServices.success('Success', 'Source added successfully');
    } catch (e) {
      setState(() {
        sourceError = "Failed to add source. Please try again.";
      });
    } finally {
      setState(() {
        isAddingSource = false;
      });
    }
  }

  Widget _buildSourceItem(String label,
      {VoidCallback? onDeleteTap, bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Container(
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
            if (onDeleteTap != null)
              GestureDetector(
                onTap: onDeleteTap,
                child: const Icon(Icons.delete_outline, color: AppColors.white),
              ),
          ],
        ),
      ),
    );
  }
}
