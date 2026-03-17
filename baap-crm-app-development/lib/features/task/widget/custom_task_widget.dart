import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTaskWidget extends StatelessWidget {
  final String title;
  final String priority;
  final String dueDate;
  final String status;
  final Color statusColor;
  final String? assignedBy;
  final String? assignedTo;
  final VoidCallback? onTap;
  final String details;

  const CustomTaskWidget({
    super.key,
    required this.title,
    required this.priority,
    required this.dueDate,
    required this.status,
    required this.statusColor,
    this.assignedBy,
    this.assignedTo,
    this.onTap,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, // Changed to white
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.black, // Changed to black
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  8.width,
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(
                          0.1), // Reduced opacity for lighter appearance
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: statusColor.withOpacity(0.3), // Lighter border
                        width:
                            1.5, // Slightly thicker border for better definition
                      ),
                    ),
                    child: Text(
                      status,
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: statusColor.withOpacity(
                            0.8), // Slightly transparent text for softer look
                        fontSize: 12,
                        fontWeight: FontWeight
                            .w600, // Increased font weight for better readability
                      ),
                    ),
                  ),
                ],
              ),
              12.height,

              // Priority and Due Date Row
              Row(
                children: [
                  Text(
                    priority,
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: _getPriorityColor(priority),
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  // Due Date
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: AppColors
                            .backgroundColor, // Changed to AppColors.backgroundColor
                      ),
                      4.width,
                      Text(
                        _formatDueDate(dueDate),
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors
                              .backgroundColor, // Changed to AppColors.backgroundColor
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                details,
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.black, // Changed to black
                  fontSize: 12,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'critical':
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return AppColors.textGreyColor;
    }
  }

  String _formatDueDate(String dueDate) {
    try {
      if (dueDate == "No due date" || dueDate.isEmpty) {
        return "No due date";
      }

      // Try to parse the date and format it
      DateTime? parsedDate = DateTime.tryParse(dueDate);
      if (parsedDate != null) {
        final now = DateTime.now();
        final difference = parsedDate.difference(now).inDays;

        if (difference < 0) {
          return "Overdue";
        } else if (difference == 0) {
          return "Today";
        } else if (difference == 1) {
          return "Tomorrow";
        } else if (difference <= 7) {
          return "$difference days";
        } else {
          return "${parsedDate.day}/${parsedDate.month}/${parsedDate.year}";
        }
      }

      return dueDate;
    } catch (e) {
      return dueDate;
    }
  }
}
