import 'package:baap_crm_app/features/profile/controller/image_picker_controller.dart';
import 'package:baap_crm_app/features/profile/controller/profile_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final ProfileController controller;
  final String name;
  final String role;
  final String phoneNumber;
  final String organization;

  const ProfileHeaderWidget({
    super.key,
    required this.controller,
    required this.name,
    required this.role,
    required this.phoneNumber,
    required this.organization
  });

  @override
  Widget build(BuildContext context) {
    final ImagePickerController imagePickerController =
        Get.find<ImagePickerController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.profileDetails?.user?.profileImage != null) {
        imagePickerController
            .setExistingImage(controller.profileDetails!.user?.profileImage);
      }
    });

    return GetBuilder<ProfileController>(
      id: controller.profileIdKey,
      builder: (controller) => Container(
        color: AppColors.skyBlueBackgroundColor,
        child: Column(
          children: [
            36.height,
            Row(
              children: [
                IconButton(
                  onPressed: () =>
                      LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.white,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: (){controller.getProfileData();},
                  icon: const Icon(
                    Icons.refresh,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            GetBuilder<ImagePickerController>(
              id: imagePickerController.imagePickerKey,
              builder: (imageController) {
                // Show loading indicator when uploading
                if (imageController.isLoading) {
                  return Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.greyTextColor.withOpacity(0.2),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                  );
                }

                return Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.greyTextColor.withOpacity(0.2),
                          border: Border.all(
                            color: AppColors.white,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildImageWidget(imageController),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: () =>
                              _handleImageUpload(context, imageController),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: AppColors.skyBlueBackgroundColor,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            10.height,
            Text(
              name.isNotEmpty ? name : "User Name",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            5.height,
            Text(
              organization.isNotEmpty ? organization : "Organization",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            5.height,
            Text(
              role.isNotEmpty ? role : "Role",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            5.height,
            Text(
              phoneNumber.isNotEmpty ? phoneNumber : "Phone Number",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            20.height,
          ],
        ),
      ),
    );
  }

  Widget _buildImageWidget(ImagePickerController imageController) {
    if (imageController.hasLocalImage) {
      return Image.file(
        imageController.imageFile!,
        fit: BoxFit.cover,
        width: 94,
        height: 94,
      );
    } else if (imageController.hasUploadedImage ||
        imageController.hasExistingImage) {
      return CachedNetworkImage(
        imageUrl: imageController.currentImageUrl,
        fit: BoxFit.cover,
        width: 94,
        height: 94,
        placeholder: (context, url) => Center(
          child: CircularProgressIndicator(
            color: AppColors.skyBlueBackgroundColor,
            strokeWidth: 2,
          ),
        ),
        errorWidget: (context, url, error) => const Icon(
          Icons.person,
          size: 50,
          color: AppColors.greyTextColor,
        ),
      );
    } else {
      return const Icon(
        Icons.person,
        size: 50,
        color: AppColors.greyTextColor,
      );
    }
  }

  Future<void> _handleImageUpload(
      BuildContext context, ImagePickerController imageController) async {
    try {
      await imageController.pickImage(context);
      if (imageController.hasUploadedImage) {
        await _updateProfileImage(imageController.uploadedImageUrl);
      }
      // ignore: empty_catches
    } catch (e) {}
  }

  Future<void> _updateProfileImage(String imageUrl) async {
    try {
      await controller.updateProfile(data: {
        'profile_image': imageUrl,
      });
      await controller.getProfileData();
    } catch (e) {
      return null;
    }
  }
}
