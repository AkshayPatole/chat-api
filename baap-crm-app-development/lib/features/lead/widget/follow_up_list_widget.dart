import 'package:baap_crm_app/features/lead/widget/lead_item_widget.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/logger_service.dart';
import '../controller/lead_controller.dart';
import 'data_not_found_widget.dart';

class FollowUpListWidget extends StatelessWidget {
  final LeadDetailController controller;

  const FollowUpListWidget({
    super.key,
    required this.controller,
  });

  Future<void> _onRefresh() async {
    controller.getAllLogsItem();
  }

  @override
  Widget build(BuildContext context) {
    try {
      if (controller.resp == null) {
        return RefreshIndicator(
          color: AppColors.skyBlueBackgroundColor,
          onRefresh: _onRefresh,
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: 300,
              child: DataNotFoundWidget(),
            ),
          ),
        );
      }

      final logs = controller.resp?.logs;
      if (logs == null || logs.isEmpty) {
        return RefreshIndicator.adaptive(
          color: AppColors.skyBlueBackgroundColor,
          onRefresh: _onRefresh,
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: 300,
              child: DataNotFoundWidget(),
            ),
          ),
        );
      }

      final filteredLogs = logs
          .where(
              (item) => item.actionType != null && item.actionType!.isNotEmpty)
          .toList();

      if (filteredLogs.isEmpty) {
        return RefreshIndicator.adaptive(
          color: AppColors.skyBlueBackgroundColor,
          onRefresh: _onRefresh,
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: 300,
              child: DataNotFoundWidget(),
            ),
          ),
        );
      }

      return RefreshIndicator.adaptive(
        color: AppColors.skyBlueBackgroundColor,
        onRefresh: _onRefresh,
        child: ListView.builder(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: filteredLogs.length,
          itemBuilder: (context, index) {
            try {
              final item = filteredLogs[index];

              if (item == null) {
                return const SizedBox.shrink();
              }

              String icon = AppImages.blueOutgoingCallIcon;
              Color iconBgColor =
                  AppColors.skyBlueBackgroundColor.withOpacity(0.1);

              final actionType = item.actionType?.toLowerCase();
              final subActionType = item.subActionType?.toLowerCase();
              // Safe switch with null check
              if (actionType == 'call') {
                if (subActionType == 'incoming') {
                  icon = AppImages.incomingCallIcon1;
                  iconBgColor =
                      AppColors.skyBlueBackgroundColor.withOpacity(0.1);
                } else if (subActionType == 'outgoing') {
                  icon = AppImages.outGoingCallIcon1;
                  iconBgColor =
                      AppColors.skyBlueBackgroundColor.withOpacity(0.1);
                } else if (subActionType == 'missed') {
                  icon = AppImages.missedCallIcon1;
                  iconBgColor = AppColors.redColorDark.withOpacity(0.1);
                } else {
                  icon = AppImages.callIcon;
                  iconBgColor = AppColors.primaryColor.withOpacity(0.1);
                }
              } else {
                switch (actionType!.toLowerCase()) {
                  case 'message':
                    icon = AppImages.greenMessangerIcon;
                    break;
                  case 'whatsapp':
                    icon = AppImages.greenWhatsAppIcon;
                    break;
                  case 'missed':
                    icon = AppImages.redMissedCallIcon;
                    break;
                  case 'email':
                    icon = AppImages.skyEmailIcon;
                    iconBgColor =
                        AppColors.skyBlueBackgroundColor.withOpacity(0.1);
                    break;
                  default:
                    icon = AppImages.blueOutgoingCallIcon;
                    iconBgColor =
                        AppColors.skyBlueBackgroundColor.withOpacity(0.1);
                }
              }
              // Safe title handling
              final title = item.actionType ?? 'Call';
              final content = item.messageContent ?? '';

              return GetBuilder<LeadDetailController>(
                id: controller.id,
                builder: (builderController) {
                  final DateTime? createdAt = item.leadDate;

                  final String date = createdAt != null
                      ? DateTimeConversion.formatShiftLogsDate(
                          createdAt.toLocal().toString())
                      : 'No date';

                  return FollowUpItemWidget(
                    title: title,
                    date: date,
                    // time: time,
                    imagePath: icon,
                    iconBgColor: iconBgColor,
                    content: content,
                    isExpanded: controller.expandedItemIndex == index,
                    onTap: () {
                      try {
                        controller.toggleExpandItem(index);
                      } catch (toggleError) {
                        LoggerService.log('Toggle expand error: $toggleError');
                      }
                    },
                    isDefaultTitle: title == 'No message content',
                    isDefaultDate: item.createdAt == null,
                    isDefaultTime: item.updatedAt == null,
                  );
                },
              );
            } catch (itemError) {
              LoggerService.log(
                  'Error building item at index $index: $itemError');
              return const SizedBox.shrink();
            }
          },
        ),
      );
    } catch (generalError) {
      LoggerService.log('General error in FollowUpListWidget: $generalError');
      return RefreshIndicator.adaptive(
        color: AppColors.skyBlueBackgroundColor,
        onRefresh: _onRefresh,
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: 300,
            child: DataNotFoundWidget(),
          ),
        ),
      );
    }
  }
}
