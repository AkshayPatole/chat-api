import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTaskBalanceCardWidget extends StatelessWidget {
  final String title;
  final int used;
  final int total;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;

  const CustomTaskBalanceCardWidget({
    super.key,
    required this.title,
    required this.used,
    required this.total,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (used / total) : 0.0;
    final cardColor = backgroundColor ?? _getCardColor(title);
    final cardTextColor = textColor ?? AppColors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.skyBlueBackgroundColor,
          borderRadius: BorderRadius.circular(8),
          // Removed the border
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Icon
            Row(
              children: [
                Icon(
                  _getStatusIcon(title),
                  size: 18,
                  color: cardColor,
                ),
                6.width,
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: cardTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            12.height,

            // Task count
            Text(
              '$used / $total tasks',
              style: AppTextStyle.smallNormalText.copyWith(
                fontSize: 12,
                color: AppColors.textGreyColor,
              ),
            ),
            8.height,

            // Progress bar
            if (total > 0)
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textGreyColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: percentage,
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getCardColor(String status) {
    switch (status.toLowerCase()) {
      case 'to do':
      case 'new':
        return Colors.blue;
      case 'in progress':
        return Colors.orange;
      case 'review':
      case 'pending':
        return Colors.purple;
      case 'done':
      case 'completed':
        return Colors.green;
      default:
        return AppColors.messageToastBgColor;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'to do':
      case 'new':
        return Icons.playlist_add_check;
      case 'in progress':
        return Icons.hourglass_empty;
      case 'review':
      case 'pending':
        return Icons.rate_review;
      case 'done':
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.task;
    }
  }
}