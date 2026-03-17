import 'dart:io';

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/task_create_controller.dart';

class TaskEnhancedAttachmentsSectionWidget extends StatelessWidget {
  final TaskCreateController controller;
  final Color? iconColor; // Added icon color parameter

  const TaskEnhancedAttachmentsSectionWidget({
    super.key,
    required this.controller,
    this.iconColor, // Default will be handled in widget
  });

  // Getter for icon color with default fallback
  Color get headerIconColor => iconColor ?? AppColors.skyBlueBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskCreateController>(
      id: controller.attachmentsStateKey,
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey.shade300, // Updated border color
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50, // Updated header background
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.attach_file,
                      color: headerIconColor, // Use updated icon color
                      size: 20,
                    ),
                    10.width,
                    Text(
                      "Attachments",
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: Colors.black87, // Updated text color to black
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (controller.selectedFiles.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: headerIconColor.withOpacity(0.1), // Use header icon color with opacity
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${controller.selectedFiles.length} file(s)",
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: headerIconColor, // Use header icon color
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // File selection buttons
                    Row(
                      children: [
                        Expanded(
                          child: _buildAttachmentButton(
                            icon: Icons.image,
                            label: "Add Images",
                            onTap: controller.pickImages,
                            color: Colors.blue,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: _buildAttachmentButton(
                            icon: Icons.description,
                            label: "Add Files",
                            onTap: controller.pickFiles,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    15.height,

                    // Display selected files
                    if (controller.selectedFiles.isNotEmpty) ...[
                      ...controller.selectedFiles.asMap().entries.map((entry) {
                        int index = entry.key;
                        File file = entry.value;
                        return _buildEnhancedFileItem(controller, file, index);
                      }),
                      if (controller.selectedFiles.length > 1 && !controller.isUploadingFiles)
                        _buildClearAllButton(() => controller.clearAllFiles()),
                    ] else
                      _buildEmptyAttachmentState(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Helper Widgets
  Widget _buildAttachmentButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 18,
            ),
            8.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedFileItem(TaskCreateController controller, File file, int index) {
    String fileName = file.path.split('/').last;
    bool isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp']
        .contains(fileName.split('.').last.toLowerCase());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100, // Updated background color to light grey
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300, // Updated border color
        ),
      ),
      child: Row(
        children: [
          // Enhanced file icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isImage 
                  ? Colors.blue.withOpacity(0.1) 
                  : Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isImage ? Icons.image : Icons.insert_drive_file,
              color: isImage ? Colors.blue : Colors.orange,
              size: 22,
            ),
          ),
          12.width,
          
          // Enhanced file info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.black87, // Updated text color to black
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                4.height,
                Row(
                  children: [
                    Text(
                      _getFileSize(file),
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: Colors.grey.shade600, // Updated text color
                        fontSize: 12,
                      ),
                    ),
                    8.width,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isImage 
                            ? Colors.blue.withOpacity(0.2) 
                            : Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        fileName.split('.').last.toUpperCase(),
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: isImage ? Colors.blue : Colors.orange,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Enhanced upload status
          if (controller.isUploadingFiles && controller.uploadingFileIndex == index) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: headerIconColor.withOpacity(0.1), // Use header icon color
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: headerIconColor, // Use header icon color
                  ),
                ),
              ),
            ),
          ] else if (controller.uploadedFiles.containsKey(fileName)) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.check,
                color: Colors.green,
                size: 18,
              ),
            ),
          ] else ...[
            GestureDetector(
              onTap: () => controller.removeFile(index),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClearAllButton(VoidCallback onTap) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: onTap,
        child: Text(
          'Clear All',
          style: AppTextStyle.smallNormalText.copyWith(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyAttachmentState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50, // Updated background color
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300, // Updated border color
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.cloud_upload_outlined,
            size: 48,
            color: Colors.grey.shade500, // Updated icon color
          ),
          12.height,
          Text(
            "No files selected",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.black87, // Updated text color to black
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          6.height,
          Text(
            "Tap the buttons above to add images or files",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.grey.shade600, // Updated text color
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getFileSize(File file) {
    int bytes = file.lengthSync();
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB"];
    int i = (bytes.bitLength - 1) ~/ 10;
    return "${(bytes / (1 << (i * 10))).toStringAsFixed(1)} ${suffixes[i]}";
  }
}