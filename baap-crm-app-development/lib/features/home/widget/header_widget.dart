import 'package:baap_crm_app/features/campaigns/widgets/add_lead_widget.dart';
import 'package:baap_crm_app/features/home/controller/home_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';
import '../../profile/controller/image_picker_controller.dart';

class HeaderWidget extends StatelessWidget {
  final String title;
  final List? calls;
  final String? campaignCount;
  final bool showBackButton;
  final bool showAddLeadButton;

  final VoidCallback? onBackPressed;
  final String? description;

  const HeaderWidget({
    super.key,
    required this.title,
    this.calls,
    this.campaignCount,
    this.showBackButton = false,
    this.onBackPressed,
    this.description,
    this.showAddLeadButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                if (showBackButton) ...[
                  InkWell(
                    onTap: onBackPressed ??
                        () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            Get.back();
                          }
                        },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Padding(
                        padding: EdgeInsets.only(left: 5),
                        child: Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  16.width,
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (description != null && description!.isNotEmpty) ...[
                        Text(
                          description!,
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                          ),
                        )
                      ]
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!showBackButton) ...[
            Row(
              children: [
                if (showAddLeadButton) ...[
                  InkWell(
                    onTap: () {
                      CommonBottomSheet.show(
                          body:
                              AddLeadWidget(homeController: HomeController()));
                    },
                    child: const Icon(Icons.person_add_alt,
                        color: AppColors.white),
                  ),
                  10.width,
                  InkWell(
                    onTap: () async {
                      HomeController homeController = Get.put(HomeController());
                      String? imagePath =
                          await homeController.openCameraAndGetImagePath();
                      if (imagePath != null) {
                        LoggerService.log('SUCCESS: Image saved at $imagePath');

                        Map<String, dynamic>? result = await homeController
                            .uploadDocumentAndGetInfo(imagePath);

                        if (result != null) {
                          LoggerService.log('API SUCCESS: Got document info');
                          result.forEach((key, value) {
                            LoggerService.log('$key: $value');
                          });
                          if (result.isNotEmpty) {
                            // ignore: use_build_context_synchronously
                            context.push(
                              AppRouter.createDocumentLead,
                              extra: result,
                            );
                          }
                        } else {
                          LoggerService.log(
                              'API FAILED: Could not process document');
                        }
                      } else {
                        LoggerService.log('FAILED: No image captured');
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: const Icon(
                      Icons.document_scanner,
                      color: AppColors.white,
                    ),
                  ),
                ],
                10.width,
                InkWell(
                  onTap: () {
                    LocalStorageKeyStrings.appNavKey.currentContext
                        ?.push(AppRouter.actionTodayScreen);
                  },
                  child: SvgPicture.asset(
                    AppImages.clockIcon,
                    width: 20,
                    height: 20,
                    colorFilter:
                        const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  ),
                ),
                16.width,
                InkWell(
                  onTap: () {
                    LocalStorageKeyStrings.appNavKey.currentContext
                        ?.push(AppRouter.profileScreen);
                  },
                  child: CircleAvatar(
                    radius: 20,
                    child: ClipOval(
                      child: _buildProfileImage(),
                    ),
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    try {
      LoggerService.log("Execute try");
      return GetBuilder<ImagePickerController>(
        init: ImagePickerController(),
        id: 'profileImage',
        builder: (controller) {
          final storage = GetStorage();
          final imageUrl = storage.read(LocalStorageKeyStrings.profileImage);
          return _buildImageWidget(imageUrl);
        },
      );
    } catch (e) {
      LoggerService.log("Execute try1");
      final storage = GetStorage();
      final imageUrl = storage.read(LocalStorageKeyStrings.profileImage);
      return _buildImageWidget(imageUrl);
    }
  }

  Widget _buildImageWidget(dynamic imageUrl) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            backgroundColor: Colors.transparent,
            radius: 22,
            child: Icon(
              Icons.person,
              color: AppColors.skyBlueBackgroundColor,
              size: 40,
            ),
          ),
          if (imageUrl != null && imageUrl.toString().isNotEmpty)
            ClipOval(
              child: Image.network(
                imageUrl.toString(),
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  } else {
                    return const SizedBox.shrink();
                  }
                },
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox.shrink();
                },
              ),
            ),
        ],
      ),
    );
  }
}
