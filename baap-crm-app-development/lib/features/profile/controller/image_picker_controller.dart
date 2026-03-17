import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../data/profile_repo.dart';
import 'profile_controller.dart';

class UploadedFile {
  final String name;
  final String type;
  final int size;
  final String url;
  final String key;

  UploadedFile({
    required this.name,
    required this.type,
    required this.size,
    required this.url,
    required this.key,
  });
}

class ImagePickerController extends GetxController {
  final String imagePickerKey = 'profileImage';
  final ImagePicker _picker = ImagePicker();
  final ProfileRepo _repo = ProfileRepo();
  ProfileController _profileController = ProfileController();

  File? imageFile;
  bool isLoading = false;
  String uploadedImageUrl = "";
  String? existingImageUrl;
  double uploadProgress = 0.0;
  final List<UploadedFile> uploadedFiles = [];
  var isUploading = false;

  @override
  void onInit() {
    super.onInit();
    loadStoredProfileImage();
    uploadedImageUrl =
        GetStorage().read(LocalStorageKeyStrings.profileImage) ?? "";
  }

  void loadStoredProfileImage() {
    final storedImageUrl =
        GetStorage().read(LocalStorageKeyStrings.profileImage);
    if (storedImageUrl != null && storedImageUrl.toString().isNotEmpty) {
      existingImageUrl = storedImageUrl.toString();
      LoggerService.log('Loaded existing profile image: $existingImageUrl');
      update([imagePickerKey]);
    }
  }

  void clearImage() {
    imageFile = null;
    uploadedImageUrl = "";
    existingImageUrl = null;
    update([imagePickerKey]);
    LoggerService.log('Image data cleared');
  }

  void setExistingImage(String? imageUrl) {
    existingImageUrl = imageUrl;
    update([imagePickerKey]);
  }

  Future<void> pickImage(BuildContext context) async {
    try {
      final imageSource = await _showImageSourceDialogue(context);
      if (imageSource == null) return;

      isLoading = true;
      update([imagePickerKey]);

      final XFile? pickedFile = await _picker.pickImage(
        source: imageSource,
      );

      if (pickedFile != null) {
        log('Image picked: ${pickedFile.path}');
        final File tempFile = File(pickedFile.path);
        final int fileSizeInBytes = await tempFile.length();
        final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);
        log('File size: $fileSizeInBytes bytes (${fileSizeInMB.toStringAsFixed(2)} MB)');
        const int maxSizeInBytes = 5 * 1024 * 1024;
        if (fileSizeInBytes > maxSizeInBytes) {
          ToastServices.warning("Image Too Large",
              "Please select an image smaller than 5 MB.");
          return;
        }

        final croppedFile = await _cropImage(pickedFile.path);
        if (croppedFile != null) {
          imageFile = File(croppedFile.path);
          LoggerService.log('Image cropped successfully');
          update([imagePickerKey]);

          await _processAndUploadImage(croppedFile.path);
        } else {
          _showToast('Info', 'Image cropping cancelled');
        }
      }
    } catch (e) {
      _handleError('Failed to pick image: ${e.toString()}');
    } finally {
      isLoading = false;
      update([imagePickerKey]);
    }
  }

  Future<void> _processAndUploadImage(String imagePath) async {
    try {
      isLoading = true;
      update([imagePickerKey]);

      final file = File(imagePath);
      if (!file.existsSync()) {
        throw Exception('Image file does not exist');
      }
      await uploadProfileImage(file);
    } catch (e) {
      _handleError('Failed to process image: ${e.toString()}');
    }
  }

  Future<void> uploadProfileImage(File file) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final response = await _repo.uploadProfilePhoto(
        clientId: clientId,
        file: file,
        onProgress: (progress) {
          LoggerService.log(
              "Upload progress: \${(progress * 100).toStringAsFixed(2)}%");
        },
      );

      if (response != null && response.key != null) {
        LoggerService.log("Upload successful. Updating profile...");
        await handleImageUploadSuccess(response.key!);
        ToastServices.success("Success", "Profile image updated");
      } else {
        ToastServices.error("Error", "Image upload failed");
      }
    } catch (e) {
      LoggerService.log("Upload error: $e");
      ToastServices.error("Error", "Something went wrong");
    }
  }

  String? profileImageKey;
  Future<bool> handleImageUploadSuccess(String imageKey) async {
    try {
      profileImageKey = imageKey;
      String crmMemberId =
          GetStorage().read(LocalStorageKeyStrings.crmMemberId);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final result = await _repo.updateProfile(
        clientId: clientId,
        crmMemberId: crmMemberId,
        data: {'profile_image': imageKey},
      );

      if (result) {
        LoggerService.log("Profile updated with new image key");
        await _profileController.getProfileData();
        return true;
      } else {
        LoggerService.log("Failed to update profile with image key");
        return false;
      }
    } catch (e) {
      LoggerService.log("Error in handleImageUploadSuccess: $e");
      return false;
    }
  }

  Future<ImageSource?> _showImageSourceDialogue(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.skyBlueBackgroundColor,
        title: Text(
          'Select Image Source',
          style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
        ),
        content: Text(
          'Choose how you want to select your profile image',
          style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text(
              'Camera',
              style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text(
              'Gallery',
              style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<CroppedFile?> _cropImage(String imagePath) async {
    try {
      return await ImageCropper().cropImage(
        sourcePath: imagePath,

        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 80, // Good balance between quality and file size
        maxWidth: 1024, // Prevent oversized images
        maxHeight: 1024,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: AppColors.skyBlueBackgroundColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
            showCropGrid: true,
            hideBottomControls: false,
            cropGridStrokeWidth: 1,
            cropGridColor: Colors.white,
            activeControlsWidgetColor: AppColors.skyBlueBackgroundColor,
            cropFrameColor: AppColors.skyBlueBackgroundColor,
            cropFrameStrokeWidth: 2,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            minimumAspectRatio: 1.0,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            rotateButtonsHidden: false,
            rotateClockwiseButtonHidden: false,
          ),
        ],
      );
    } catch (e) {
      log('Error cropping image: $e');
      return null;
    }
  }

  void _showToast(String title, String message) {
    ToastServices.warning(title, message);
  }

  void _handleError(String errorMessage) {
    isLoading = false;
    isUploading = false;
    uploadProgress = 0.0;
    update([imagePickerKey]);
    ToastServices.error("Error", errorMessage);
    log('ImagePickerController Error: $errorMessage');
  }

  // Getters
  bool get hasLocalImage => imageFile != null;
  bool get hasUploadedImage => uploadedImageUrl.isNotEmpty;
  bool get hasExistingImage =>
      existingImageUrl != null && existingImageUrl!.isNotEmpty;
  bool get hasAnyImage => hasLocalImage || hasUploadedImage || hasExistingImage;

  String get currentImageUrl {
    if (hasUploadedImage) return uploadedImageUrl;
    if (hasExistingImage) return existingImageUrl!;
    return '';
  }

  String get imageUrlForApi {
    if (hasUploadedImage) return uploadedImageUrl;
    if (hasExistingImage) return existingImageUrl!;
    return '';
  }

  String get displayImageUrl {
    // For display purposes, prefer the most recent image
    if (hasUploadedImage) return uploadedImageUrl;
    if (hasExistingImage) return existingImageUrl!;
    return '';
  }

  // Method to manually refresh image from storage
  void refreshImageFromStorage() {
    loadStoredProfileImage();
  }

  // Method to validate if current image URL is accessible
  Future<bool> validateImageUrl(String url) async {
    try {
      final response = await Dio().head(url);
      return response.statusCode == 200;
    } catch (e) {
      log('Image validation failed for URL: $url, Error: $e');
      return false;
    }
  }
}
