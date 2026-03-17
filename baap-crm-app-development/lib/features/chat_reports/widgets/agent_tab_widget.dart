import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';

class AgentTabCardWidget extends StatelessWidget {
  final Map<String, dynamic> item;

  const AgentTabCardWidget({super.key, required this.item});

  Color _getTagColor(String tagColor) {
    switch (tagColor.toLowerCase()) {
      case 'red':
        return Colors.red.withOpacity(0.2);
      case 'green':
        return Colors.green.withOpacity(0.2);
      case 'blue':
        return Colors.blue.withOpacity(0.2);
      case 'orange':
        return Colors.orange.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getTagTextColor(String tagColor) {
    switch (tagColor.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'orange':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '--',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                6.height,
                Text(
                  item['phone'] ?? '--',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getTagColor(item['tagColor'] ?? ''),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  item['tag'] ?? '--',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: _getTagTextColor(item['tagColor'] ?? ''),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              6.height,
              Text(
                item['location'] ?? '--',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
