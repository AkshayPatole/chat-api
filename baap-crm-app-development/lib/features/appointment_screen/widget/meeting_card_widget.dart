import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/office_book_webluncher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../controller/appointment_controller.dart';

class MeetingCardWidget extends StatelessWidget {
  final int index;
  final String name;
  final String time;
  final String date;
  final String duration;
  final String priority;
  final String location;
  final Color? titleColor;
  final Color? subColor;
  final String status;
  final Color? buttonColor;
  final Color cardColor;
  final bool alwaysExpanded;
  final bool isExpanded;
  final List<Map<String, String>> participants;
  final String? meetingLink;
  final bool showDate;
  final String targetUserId;

  const MeetingCardWidget({
    super.key,
    required this.index,
    required this.name,
    required this.time,
    required this.date,
    required this.duration,
    required this.priority,
    required this.location,
    required this.status,
    required this.cardColor,
    required this.participants,
    required this.alwaysExpanded,
    required this.isExpanded,
    this.titleColor,
    this.subColor,
    this.buttonColor,
    this.meetingLink,
    this.showDate = true,
    required this.targetUserId,
  });

  String _formatUtcToLocalTime(String time) {
    try {
      DateTime utcTime = DateTime.parse(time).toUtc();
      DateTime localTime = utcTime.toLocal();
      return DateFormat("hh:mm a").format(localTime);
    } catch (e) {
      return time;
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final String loggedInUserIdLocal =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isExpanded || alwaysExpanded
                ? [
                    AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                    AppColors.skyBlueBackgroundColor.withOpacity(0.05),
                  ]
                : [
                    AppColors.white,
                    AppColors.white.withOpacity(0.95),
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded || alwaysExpanded
                ? AppColors.skyBlueBackgroundColor.withOpacity(0.2)
                : Colors.grey.shade200,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            // Main card content
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      // Left side - Meeting info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Meeting name with priority indicator
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: _getPriorityColor(priority),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                12.width,
                                Expanded(
                                  child: Text(
                                    name,
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.black,
                                      letterSpacing: -0.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            10.height,
                            Row(
                              children: [
                                // Only show date if showDate is true
                                if (showDate) ...[
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  6.width,
                                  Text(
                                    date,
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  16.width,
                                ],
                                Icon(
                                  Icons.access_time_outlined,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                6.width,
                                Text(
                                  _formatUtcToLocalTime(time),
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getStatusColor(status).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _capitalizeFirstLetter(status),
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getStatusColor(status),
                              ),
                            ),
                          ),

                          12.height,

                          // Participants preview or expand button
                          if (!isExpanded && !alwaysExpanded) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Participants stack
                                if (participants.isNotEmpty) ...[
                                  SizedBox(
                                    width: 60,
                                    height: 30,
                                    child: Stack(
                                      children: [
                                        for (int i = 0;
                                            i < participants.take(3).length;
                                            i++)
                                          Positioned(
                                            left: i * 15.0,
                                            child: Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.1),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 1),
                                                  ),
                                                ],
                                              ),
                                              child: CircleAvatar(
                                                radius: 13,
                                                backgroundImage: participants[i]
                                                                ['userImage']
                                                            ?.startsWith(
                                                                'http') ==
                                                        true
                                                    ? NetworkImage(
                                                        participants[i]
                                                            ['userImage']!)
                                                    : AssetImage(participants[i]
                                                                ['userImage'] ??
                                                            AppImages
                                                                .appUserHeaderImageIcon)
                                                        as ImageProvider,
                                              ),
                                            ),
                                          ),
                                        if (participants.length > 3)
                                          Positioned(
                                            left: 45,
                                            child: Container(
                                              width: 30,
                                              height: 30,
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '+${participants.length - 3}',
                                                  style: AppTextStyle
                                                      .mediumNormalText
                                                      .copyWith(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.grey.shade700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  8.width,
                                ],

                                // Expand button
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.skyBlueBackgroundColor
                                        .withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: AppColors.skyBlueBackgroundColor,
                                      size: 20,
                                    ),
                                    onPressed: () => _toggleCard(),
                                  ),
                                ),
                              ],
                            ),
                          ] else if (!alwaysExpanded) ...[
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.skyBlueBackgroundColor
                                    .withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.keyboard_arrow_up,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 20,
                                ),
                                onPressed: () => _toggleCard(),
                              ),
                            ),
                          ],

                          8.height,
                          // Duration
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${duration}min",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Expanded content
            if (isExpanded || alwaysExpanded) ...[
              Container(
                width: double.infinity,
                height: 1,
                color: Colors.grey.shade200,
              ),
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Details row
                    Row(
                      children: [
                        Expanded(
                          child: _buildDetailItem(
                            icon: Icons.flag_outlined,
                            label: "Priority",
                            value: _capitalizeFirstLetter(priority),
                            color: _getPriorityColor(priority),
                          ),
                        ),
                        20.width,
                        Expanded(
                          child: _buildDetailItem(
                            icon: Icons.location_on_outlined,
                            label: "Location",
                            value: location,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),

                    20.height,

                    // Participants section
                    if (participants.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 20,
                            color: Colors.grey.shade700,
                          ),
                          8.width,
                          Text(
                            "Participants (${participants.length})",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                      16.height,
                      _buildParticipantsList(),
                      20.height,
                    ],

                    // Action buttons section
                    Column(
                      children: [
                        // Accept/Reject buttons for pending appointments
                        if (status.toLowerCase() == 'pending' &&
                            loggedInUserIdLocal == targetUserId) ...[
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _handleAcceptAppointment(context),
                                  icon: const Icon(Icons.check_circle_outlined,
                                      size: 18),
                                  label: Text(
                                    "Accept",
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade600,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                  ),
                                ),
                              ),
                              12.width,
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _handleRejectAppointment(context),
                                  icon: const Icon(Icons.cancel_outlined,
                                      size: 18),
                                  label: Text(
                                    "Reject",
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          16.height,
                        ],

                        // Join Meeting button (always visible if meeting link exists)
                        if (meetingLink != null && meetingLink!.isNotEmpty) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _handleJoinMeeting(context),
                              icon:
                                  const Icon(Icons.videocam_outlined, size: 20),
                              label: Text(
                                "Join Meeting",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColors.skyBlueBackgroundColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Show disabled join button if no meeting link
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: null,
                              icon: Icon(Icons.videocam_off_outlined,
                                  size: 20, color: Colors.grey.shade400),
                              label: Text(
                                "No Meeting Link",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.grey.shade400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantsList() {
    if (participants.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          "No participants",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
      );
    }

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: participants.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.only(
                right: index < participants.length - 1 ? 12 : 0),
            child: _buildParticipantItem(
              participants[index]['userImage'] ??
                  AppImages.appUserHeaderImageIcon,
              participants[index]['userName'] ?? "Unknown",
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              6.width,
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          6.height,
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantItem(String imageUrl, String name,
      {bool isCurrentUser = false}) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 80,
        maxWidth: 140,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppColors.skyBlueBackgroundColor.withOpacity(0.1)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrentUser
              ? AppColors.skyBlueBackgroundColor.withOpacity(0.3)
              : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 1,
              ),
            ),
            child: CircleAvatar(
              radius: 11,
              backgroundImage: imageUrl.startsWith('http')
                  ? NetworkImage(imageUrl)
                  : AssetImage(imageUrl) as ImageProvider,
            ),
          ),
          8.width,
          Flexible(
            child: Text(
              name,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isCurrentUser
                    ? AppColors.skyBlueBackgroundColor
                    : Colors.grey.shade700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'urgent':
        return Colors.red.shade600;
      case 'medium':
        return Colors.orange.shade600;
      case 'low':
        return Colors.green.shade600;
      default:
        return Colors.blue.shade600;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'scheduled':
      case 'accepted':
        return Colors.green.shade600;
      case 'pending':
        return Colors.orange.shade600;
      case 'cancelled':
      case 'canceled':
      case 'rejected':
        return Colors.red.shade600;
      case 'completed':
        return Colors.blue.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  void _toggleCard() {
    final controller = Get.find<GetAllAppoinmentController>();
    controller.toggleCard(index);
  }

  void _handleAcceptAppointment(BuildContext context) {
    try {
      LoggerService.log("=== WIDGET Accept Button Pressed ===");
      LoggerService.log("Index: $index");

      final controller = Get.find<GetAllAppoinmentController>();
      controller.acceptAppointment(index);
    } catch (e) {
      LoggerService.log("Error in _handleAcceptAppointment: $e");
      _showErrorSnackbar(context, 'Error', 'Failed to accept appointment: $e');
    }
  }

  void _handleRejectAppointment(BuildContext context) {
    try {
      LoggerService.log("=== WIDGET Reject Button Pressed ===");
      LoggerService.log("Index: $index");

      final controller = Get.find<GetAllAppoinmentController>();
      controller.rejectAppointment(index, context);
    } catch (e) {
      LoggerService.log("Error in _handleRejectAppointment: $e");
      _showErrorSnackbar(context, 'Error', 'Failed to reject appointment: $e');
    }
  }

  void _handleJoinMeeting(BuildContext context) {
    try {
      LoggerService.log("=== WIDGET Join Meeting Button Pressed ===");
      LoggerService.log("Meeting Link: $meetingLink");

      if (meetingLink != null && meetingLink!.isNotEmpty) {
        launchWebUrl(meetingLink!);

        // Show success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.videocam, color: Colors.white),
                8.width,
                const Text('Launching meeting...'),
              ],
            ),
            backgroundColor: Colors.blue.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        _showErrorSnackbar(context, 'Error', 'No meeting link available');
      }
    } catch (e) {
      LoggerService.log("Error in _handleJoinMeeting: $e");
      _showErrorSnackbar(context, 'Error', 'Failed to join meeting: $e');
    }
  }

  void _showErrorSnackbar(BuildContext context, String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade100,
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            12.width,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.red.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
