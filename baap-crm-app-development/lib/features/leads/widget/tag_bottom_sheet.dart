// ignore_for_file: use_build_context_synchronously

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../profile/controller/profile_controller.dart';

class TagBottomSheet extends StatelessWidget {
  const TagBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    final TextEditingController tagController = TextEditingController();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tags',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  4.height,
                    Text(
                      "Search by tags",
                      style: AppTextStyle.hintStyle
                          .copyWith(fontWeight: FontWeight.w700,color: AppColors.textGreyColor,fontSize: 17),
                    ),
                    26.height,

                    // TextField
                    GetBuilder<ProfileController>(
                        id: profileController.tagsId,
                        builder: (controller) {
                          return Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: tagController,
                                  cursorColor: AppColors.textGreyColor,
                                  decoration: InputDecoration(
                                    suffixIcon: controller.isLoading
                                        ? Container(
                                            width: 24,
                                            height: 24,
                                            padding: const EdgeInsets.all(8),
                                            child:
                                                const CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.textGreyColor,
                                            ),
                                          )
                                        : GestureDetector(
                                            onTap: () async {
                                              if (tagController.text.isEmpty)
                                                return;
                                              bool success =
                                                  await controller.createTag(
                                                      tagController.text);

                                              if (success) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                        'tags added successfully'),
                                                    backgroundColor:
                                                        Colors.green,
                                                    duration:
                                                        Duration(seconds: 2),
                                                  ),
                                                );
                                                tagController.clear();
                                              } else {
                                              
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                        'Failed to add tags'),
                                                    backgroundColor: Colors.red,
                                                    duration:
                                                        Duration(seconds: 2),
                                                  ),
                                                );
                                              }
                                            },
                                            child: const Icon(
                                              Icons.add,
                                              color: AppColors.textGreyColor,
                                            ),
                                          ),
                                    hintText: 'Add Tags',
                                    hintStyle:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      fontSize: 16,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                          color:
                                              AppColors.skyBlueBackgroundColor),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                          color:
                                              AppColors.skyBlueBackgroundColor),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                          color:
                                              AppColors.skyBlueBackgroundColor),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),

                    10.height,

                    // Tag List
                    GetBuilder<ProfileController>(
                      id: profileController.tagsId,
                      builder: (controller) {
                        if (controller.isLoading) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (controller.getAllResponseModel == null ||
                            controller.getAllResponseModel!.tags == null ||
                            controller.getAllResponseModel!.tags!.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: Text('No Tags available')),
                          );
                        }

                        return Column(
                          children:
                              controller.getAllResponseModel!.tags!.map((tag) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildTagItem(
                                tag.name ?? 'Unknown',
                                onDeleteTap: tag.tagId != null
                                    ? () async {
                                        final shouldDelete =
                                            await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            title:  Text('Delete Tag',style:AppTextStyle.largeHeader.copyWith(),),
                                            content: Text(
                                                'Are you sure you want to delete ${tag.name} tag?',style:AppTextStyle.mediumNormalText.copyWith(color: AppColors.greyTextColor),),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                    context, false),
                                                child:  Text('Cancel',style:AppTextStyle.largeHeader.copyWith()),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                    context, true),
                                                child:  Text('Delete',style:AppTextStyle.largeHeader.copyWith(color: AppColors.loginButtonColor)),
                                              ),
                                            ],
                                          ),
                                        );

                                        if (shouldDelete == true) {
                                          bool success = await controller
                                              .deleteTags(tag.tagId!);
                                          if (success) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Tag deleted successfully'),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    : null,
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const Spacer(), 
                    // Search Button
                    SizedBox(width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.skyBlueBackgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 10),
                          elevation: 2,
                        ),
                        onPressed: () {},
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.white,
                        ),
                        label: Text(
                          "Search",
                          style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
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
          Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onDoubleTap: onDeleteTap,
            child: const Icon(Icons.delete_outline, color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
