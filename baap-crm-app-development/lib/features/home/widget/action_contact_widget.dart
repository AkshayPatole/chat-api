
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../controller/action_contact_controller.dart';
import '../model/today_in_action_response_model.dart';
import 'action_shimmer_widget.dart';

enum ActionType { today, inprogress, pending, done }
class ActionContactWidget extends StatefulWidget {
  final ActionContactController actionContactController;
  final bool isToday;
   final ActionType actionType;

  const ActionContactWidget({
    super.key,
    required this.actionContactController,
    this.isToday = true,required  this.actionType,
  });

  @override
  State<ActionContactWidget> createState() => _ActionContactWidgetState();
}

class _ActionContactWidgetState extends State<ActionContactWidget> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ActionContactController>(
       id: _getUpdateId(),
      builder: (controller) {
        final dataList = _getDataList(controller);
        final isLoading = _getLoadingState(controller);
        if (isLoading) {
          return const ActionShimmerWidget();
        }

        return Column(
          children: [
               if (widget.actionType == ActionType.today) 
              _buildNotificationStatus(controller),

            // List view
            Expanded(
              child: dataList == null || dataList.isEmpty
                  ? _buildEmptyState(controller)
                  : _buildActionsList(dataList),
            ),
          ],
        );
      },
    );
  }

  String _getUpdateId() {
    switch (widget.actionType) {
      case ActionType.today:
        return widget.actionContactController.actionKey;
      case ActionType.inprogress:
        return widget.actionContactController.inprogressActionKey;
      case ActionType.pending:
        return widget.actionContactController.pendingActionKey;
      case ActionType.done:
        return widget.actionContactController.doneActionKey;
    }
  }

  List<ActionData>? _getDataList(ActionContactController controller) {
    switch (widget.actionType) {
      case ActionType.today:
        return controller.todayActionsResponse?.data;
      case ActionType.inprogress:
        return controller.inprogressActionsResponse?.data;
      case ActionType.pending:
        return controller.pendingActionsResponse?.data;
      case ActionType.done:
        return controller.doneActionsResponse?.data;
    }
  }

  bool _getLoadingState(ActionContactController controller) {
    switch (widget.actionType) {
      case ActionType.today:
        return controller.allActionsLoading;
      case ActionType.inprogress:
        return controller.inprogressActionsLoading;
      case ActionType.pending:
        return controller.pendingActionsLoading;
      case ActionType.done:
        return controller.doneActionsLoading;
    }
  }


  Widget _buildNotificationStatus(ActionContactController controller) {
    final nextNotification = controller.nextNotification;
    final count = controller.scheduledNotificationsCount;

    if (count == 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule, color: Colors.blue, size: 20),
          8.width,
          Expanded(
            child: Text(
              '$count notification${count > 1 ? 's' : ''} scheduled${nextNotification != null ? ' • Next: ${DateFormat('MMM d, hh:mm a').format(nextNotification.scheduledTime.toLocal())}' : ''}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.blue.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ActionContactController controller) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [DataNotFoundWidget()],
    );
  }

  Widget _buildActionsList(List<ActionData> dataList) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: dataList.length,
      itemBuilder: (context, index) {
        final item = dataList[index];
        return _buildActionItem(
          leadId: item.leadId ?? "",
          isScheduled: item.isSchedule ?? false,
          messageType: item.messageType ?? "--",
          name: item.action?.name ?? "--",
          message: item.message ?? "--",
          status: item.status ?? "--",
          actionLogId: item.actionLogId ?? "",
          messageTime: item.messageTime,
          actionData: item,
        );
      },
    );
  }

  Widget _buildActionItem({
    required String messageType,
    required String name,
    required String message,
    required bool isScheduled,
    required String status,
    required String leadId,
    required String actionLogId,
    String? messageTime,
    ActionData? actionData,
  }) {
    final iconData = _getIconStyle(messageType);
    final bool hasScheduledTime = messageTime != null &&
        DateTime.parse(messageTime).isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconData['background'],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SvgPicture.asset(
                    iconData['icon'],
                    height: 22,
                    // ignore: deprecated_member_use
                    color: iconData['color'],
                  ),
                ),
              ),
              16.width,

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    4.height,
                    Row(
                      children: [
                        _buildStatusBadge(status),
                        if (hasScheduledTime) ...[
                          8.width,
                          const Icon(Icons.schedule,
                              size: 16, color: Colors.orange),
                          4.width,
                          Text(
                            DateFormat('MMM d, hh:mm a')
                                .format(DateTime.parse(messageTime).toLocal()),
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 12,
                              color: Colors.orange.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                    8.height,
                    InkWell(
                      onTap: () {
                        if (message.toString().length > 60) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                'Message',
                                style: AppTextStyle.largeHeader.copyWith(
                                    color: AppColors.skyBlueBackgroundColor),
                              ),
                              content: Text(
                                message.toString(),
                                style: AppTextStyle.mediumNormalText.copyWith(),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text(
                                    'Close',
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: AppColors.skyBlueBackgroundColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      child: Text(
                        message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (!isScheduled) ...[
                12.width,
                InkWell(
                  onTap: () => _showBottomSheet(
                    actionLogId: actionLogId,
                    name: name,
                    status: status,
                    leadId: leadId,
                    actionData: actionData,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconData['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_outlined,
                      size: 16,
                      color: iconData['color'],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showBottomSheet({
    required String name,
    required String status,
    required String leadId,
    required String actionLogId,
    ActionData? actionData,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      backgroundColor: Colors.white,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Action Details",
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            16.height,
            Text("Name",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: Colors.black54,
                )),
            4.height,
            Text(name,
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                )),
            12.height,
            Text("Status",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: Colors.black54,
                )),
            4.height,
            _buildStatusBadge(status),
            16.height,

            // Add urgent notification button
            if (actionData != null && status.toLowerCase() == "pending")
              8.height,
            Center(
              child: PrimaryElevatedButton(
                height: 45,
                label: "View Lead Details",
                fontSize: 14,
                onPressed: () {
                  context.push(AppRouter.leadDetailsScreen, extra: leadId);
                },
              ),
            ),
            15.height,
            if (status.toLowerCase() == "pending")
              PrimaryElevatedButton(
                height: 45,
                onPressed: () {
                  widget.actionContactController.updateActionStatus(
                    actionLogId: actionLogId,
                    payload: {"status": "inprogress"},
                  );
                  Navigator.pop(context);
                },
                label: "Start",
                buttonColor: AppColors.skyBlueBackgroundColor,
              )
            else if (status.toLowerCase() == "inprogress")
              PrimaryElevatedButton(
                onPressed: () {
                  widget.actionContactController.updateActionStatus(
                    actionLogId: actionLogId,
                    payload: {"status": "done"},
                  );
                  Navigator.pop(context);
                },
                label: "Mark As Done",
                buttonColor: AppColors.skyBlueBackgroundColor,
              ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getIconStyle(String messageType) {
    switch (messageType.toLowerCase()) {
      case "call":
        return {
          "icon": AppImages.callIcon,
          "color": Colors.blue,
          "background": Colors.blue.withOpacity(0.1),
        };
      case "whatsapp": 
        return {
          "icon": AppImages.whatsAppIcon,
          "color": Colors.green,
          "background": Colors.green.withOpacity(0.1),
        };
      case "email":
        return {
          "icon": AppImages.skyEmailIcon,
          "color": Colors.red,
          "background": Colors.red.withOpacity(0.1),
        };
      default:
        return {
          "icon": AppImages.errorToastIcon,
          "color": Colors.grey,
          "background": Colors.grey.withOpacity(0.1),
        };
    }
  }

  Widget _buildStatusBadge(String status) {
    final lowerStatus = status.toLowerCase();
    Color color;

    switch (lowerStatus) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'inprogress':
        color = Colors.blue;
        break;
      case 'done':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toLowerCase() == "inprogress"
            ? "In Progress"
            : status,
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
