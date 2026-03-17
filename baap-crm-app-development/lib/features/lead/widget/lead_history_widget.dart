import 'package:baap_crm_app/features/lead/widget/lead_history_shimmer_widget.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/lead_controller.dart';

class LeadHistoryWidget extends StatelessWidget {
  final LeadDetailController controller;

  const LeadHistoryWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: GetBuilder<LeadDetailController>(
        id: controller.historySectionKey,
        builder: (controller) {
          if (controller.leadsHistory == null) {
            return const LeadHistoryShimmer();
          }

          final historyData = controller.leadsHistory?.logs ?? [];
          final reversedHistory = historyData.reversed.toList();

          // If no history data, show empty state
          if (reversedHistory.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                10.height,
                Text(
                  'Lead History',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    color: AppColors.textGreyColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                15.height,
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Center(
                    child: Text(
                      'No history available',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              10.height,
              Text(
                'Lead History',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: AppColors.textGreyColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              15.height,
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: reversedHistory.length,
                itemBuilder: (context, index) {
                  final log = reversedHistory[index];
                  final previousLog = index < reversedHistory.length - 1
                      ? reversedHistory[index + 1]
                      : null;

                  return _buildHistoryCard(
                    context: context,
                    log: log,
                    previousLog: previousLog,
                    assignedToUser: log.assignedTo?.userName ?? 'Unknown User',
                    date: DateTimeConversion.formatShiftLogsDate(
                        log.createdAt.toString()),
                    status: log.statusName ?? '',
                    index: index,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

Widget _buildHistoryCard({
  required BuildContext context,
  required dynamic log,
  required dynamic previousLog,
  required String assignedToUser,
  required String date,
  required String status,
  required int index,
}) {
  final historyColors = [
    [Colors.blue.shade50, Colors.blue.shade600],
    [Colors.green.shade50, Colors.green.shade600],
    [Colors.purple.shade50, Colors.purple.shade600],
    [Colors.orange.shade50, Colors.orange.shade600],
    [Colors.teal.shade50, Colors.teal.shade600],
    [Colors.indigo.shade50, Colors.indigo.shade600],
    [Colors.pink.shade50, Colors.pink.shade600],
  ];

  final colorPair = historyColors[index % historyColors.length];
  final bgColor = colorPair[0];
  final accentColor = colorPair[1];

  // Fix the assignment flow logic
  final currentUser = assignedToUser;
  final previousUser = previousLog?.assignedTo?.userName ?? '';

  // Show assignment flow only if there's a meaningful change
  final hasAssignmentFlow = previousUser.isNotEmpty &&
      currentUser.isNotEmpty &&
      previousUser != currentUser &&
      currentUser != 'Unknown User' &&
      previousUser != 'Unknown User';

  // Don't show empty cards
  final hasContent = date != 'Unknown Date' ||
      status.isNotEmpty ||
      hasAssignmentFlow ||
      (currentUser.isNotEmpty && currentUser != 'Unknown User');

  if (!hasContent) {
    return const SizedBox.shrink();
  }

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (date != 'Unknown Date' && date != 'Invalid Date') ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          6.width,
                          Text(
                            date,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (status.isNotEmpty) ...[
                        12.height,
                        _buildStatusBadge(status),
                      ],
                    ],
                  ),
                ],
                if (hasAssignmentFlow) ...[
                  12.height,
                  _buildAssignmentFlow(
                    fromUser: previousUser,
                    toUser: currentUser,
                    accentColor: accentColor,
                  ),
                ],
                if (!hasAssignmentFlow &&
                    currentUser.isNotEmpty &&
                    currentUser != 'Unknown User') ...[
                  12.height,
                  _buildCurrentAssignee(currentUser, accentColor),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildCurrentAssignee(String assignedToUser, Color accentColor) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: accentColor.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: accentColor.withOpacity(0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.person,
          size: 16,
          color: accentColor,
        ),
        6.width,
        Text(
          'Assigned to: $assignedToUser',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: accentColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget _buildAssignmentFlow({
  required String fromUser,
  required String toUser,
  required Color accentColor,
}) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: accentColor.withOpacity(0.05),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: accentColor.withOpacity(0.1)),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildUserBadge(
            toUser,
            'From',
            Colors.red.shade50,
            Colors.red.shade600,
            Icons.person_add,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.skyBlueBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 16,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: _buildUserBadge(
            fromUser,
            'To',
            Colors.green.shade50,
            Colors.green.shade600,
            Icons.person_remove,
          ),
        ),
      ],
    ),
  );
}

Widget _buildUserBadge(
  String userName,
  String label,
  Color bgColor,
  Color textColor,
  IconData icon,
) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: textColor.withOpacity(0.2)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: textColor),
        4.height,
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 10,
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        2.height,
        Text(
          userName.isEmpty ? 'Unknown' : userName,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: AppColors.greyTextColor,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

Widget _buildStatusBadge(String status) {
  Color statusColor = _getStatusColor(status);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: statusColor,
          shape: BoxShape.circle,
        ),
      ),
      6.width,
      Text(
        'Status: $status',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 12,
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

Color _getStatusColor(String status) {
  // Status la clean kara - spaces, underscores remove kara ani lowercase kara
  String cleanStatus =
      status.toLowerCase().trim().replaceAll(' ', '').replaceAll('_', '');

  if (cleanStatus.contains('active') || cleanStatus.contains('open')) {
    return Colors.green;
  } else if (cleanStatus.contains('pending') || cleanStatus.contains('wait')) {
    return Colors.orange;
  } else if (cleanStatus.contains('closed') ||
      cleanStatus.contains('complete') ||
      cleanStatus.contains('done')) {
    return Colors.blue;
  } else if (cleanStatus.contains('cancel') || cleanStatus.contains('reject')) {
    return Colors.red;
  } else if (cleanStatus.contains('progress') ||
      cleanStatus.contains('working')) {
    return Colors.purple;
  } else {
    return Colors.grey;
  }
}
