
// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/lead/widget/create_action_widget.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/features/lead/model/get_all_action_model.dart';
import '../../../utils/constants/app_images.dart';
import '../controller/lead_controller.dart';
import 'get_all_action_shimmer.dart';

class GetActionsViewWidget extends StatelessWidget {
  final LeadDetailController controller;

  const GetActionsViewWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    controller.getAllActions();
    return GetBuilder<LeadDetailController>(
      id: controller.actionsViewKeys,
      builder: (controller) => controller.showCreateAction
          ? CreateActionWidget(
              controller: controller,
              formKey: controller.createActionFromKey,
            )
          : _buildActionsListView(context),
    );
  }

  Widget _buildActionsListView(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _buildHeader(),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                10.height,
                _buildContent(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Lead Actions',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        GestureDetector(
          onTap: () {
            controller.toggleCreateActionView(true);
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.skyBlueBackgroundColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.add,
              color: Colors.white,
              size: 20,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildContent() {
    if (controller.isLoading) {
      return _buildShimmerEffect();
    }

    if (controller.action?.data == null || controller.action!.data!.isEmpty) {
      return _buildEmptyState();
    }

    return _buildActionsList();
  }

  Widget _buildShimmerEffect() {
    return Column(
      children: List.generate(4, (index) => _buildShimmerCard()),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _buildShimmerBox(width: 120, height: 16),
                    8.width,
                    _buildShimmerBox(width: 60, height: 14),
                  ],
                ),
                _buildShimmerBox(width: 24, height: 24, isCircular: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Container(
              height: 1,
              color: Colors.grey.shade200,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildShimmerBox(width: 20, height: 20, isCircular: true),
                12.width,
                _buildShimmerBox(width: 150, height: 16),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildShimmerBox(width: 20, height: 20, isCircular: true),
                12.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildShimmerBox(width: double.infinity, height: 16),
                      8.height,
                      _buildShimmerBox(width: 200, height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerBox(
      {required double width,
      required double height,
      bool isCircular = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1000),
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: isCircular
            ? BorderRadius.circular(height / 2)
            : BorderRadius.circular(4),
        gradient: LinearGradient(
          begin: const Alignment(-1.0, 0.0),
          end: const Alignment(1.0, 0.0),
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade100,
            Colors.grey.shade300,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: const ShimmerWidget(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.schedule_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          16.height,
          Text(
            'No Actions Scheduled',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          8.height,
          Text(
            'Tap the + button to create your first action',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsList() {
    return ListView.separated(
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.action!.data!.length,
      separatorBuilder: (context, index) => 15.height,
      itemBuilder: (context, index) {
        final actionData = controller.action!.data![index];
        return _buildActionCard(actionData, context);
      },
    );
  }

  Widget _buildActionCard(Datum actionData, BuildContext context) {
    final bool isAutomatic = actionData.isSchedule == true;

    final Color cardColor = isAutomatic
        ? const Color(0xFFF0F9FF) // Light blue for automatic
        : const Color(0xFFF7FDF7); // Light green for manual

    final Color borderColor = isAutomatic
        ? const Color(0xFFBFDBFE) // Blue border for automatic
        : const Color(0xFFBBF7D0); // Green border for manual

    final Color badgeColor = isAutomatic
        ? const Color(0xFF3B82F6) // Blue badge for automatic
        : const Color(0xFF10B981); // Green badge for manual

    final Color badgeBackground = isAutomatic
        ? const Color(0xFFDBeafe) // Light blue background
        : const Color(0xFFD1FAE5); // Light green background

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with gradient background
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isAutomatic
                    ? [Colors.blue.shade50, Colors.blue.shade50]
                    : [Colors.green.shade50, Colors.green.shade50],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: _buildActionHeader(
                actionData, context, badgeColor, badgeBackground),
          ),

          // Content area
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildActionDateTime(actionData),
                12.height,
                _buildActionMessage(actionData),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionHeader(Datum actionData, BuildContext context,
      Color badgeColor, Color badgeBackground) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getMessageTypeColor(actionData.messageType)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _getMessageTypeIcon(actionData.messageType),
               
                       
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getActionTypeText(actionData.messageType),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                    4.height,
                    // Enhanced badge design
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          actionData.isSchedule == true
                              ? Icons.schedule
                              : Icons.touch_app,
                          size: 12,
                          color: badgeColor,
                        ),
                        4.width,
                        Text(
                          actionData.isSchedule == true
                              ? "Automatic"
                              : "Manual",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeColor,
                          ),
                        ),
                      ],
                    ),
                    4.height,
                    Text(
                      "- ${actionData.assignedUser?.firstName ?? "--"} ${actionData.assignedUser?.lastName ?? ""} ",
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.backgroundColor,
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            controller.deleteScheduledAction(
              actionId: actionData.actionLogId.toString(),
              context: context,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade100),
            ),
            child: Icon(
              Icons.delete_outline,
              color: Colors.red.shade400,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionDateTime(Datum actionData) {
    if (actionData.messageTime == null || actionData.messageTime!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, color: Colors.grey.shade600, size: 16),
          8.width,
          Text(
            DateTimeConversion.formatShiftLogsDate(
                actionData.messageTime.toString()),
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionMessage(Datum actionData) {
    if (actionData.message == null || actionData.message!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.message_outlined, color: Colors.grey.shade600, size: 16),
          12.width,
          Expanded(
            child: Text(
              actionData.message!,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getActionTypeText(String? messageType) {
    switch (messageType?.toLowerCase()) {
      case 'whatsapp':
        return 'WhatsApp Message';
      case 'sms':
        return 'SMS Message';
      case 'email':
        return 'Email Message';
      case 'call':
        return 'Phone Call';
      default:
        return 'Scheduled Message';
    }
  }

  Widget _getMessageTypeIcon(String? messageType) {
    switch (messageType?.toLowerCase()) {
      case 'whatsapp':
        return SvgPicture.asset(
          AppImages.whatsAppIcon,
          width: 18,
          height: 18,
          color: const Color(0xFF25D366)
        );
      case 'sms':
        return SvgPicture.asset(
          AppImages.messageToastIcon,
          width: 18,
          height: 18,
           color: const Color(0xFF2196F3)
        );
      case 'email':
        return SvgPicture.asset(
          AppImages.skyEmailIcon,
          width: 18,
          height: 18,
           color: const Color(0xFFEA4335)
        );
      case 'call':
        return SvgPicture.asset(
          AppImages.callIcon,
          width: 18,
          height: 18,
           color: Colors.blue
        );
      default:
        return Icon(
          Icons.chat_bubble_outline,
          color: _getMessageTypeColor(messageType),
          size: 18,
        );
    }
  }

  Color _getMessageTypeColor(String? messageType) {
    switch (messageType?.toLowerCase()) {
      case 'whatsapp':
        return const Color(0xFF25D366);
      case 'sms':
        return const Color(0xFF2196F3);
      case 'email':
        return const Color(0xFFEA4335);
      case 'call':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFFFF9800);
    }
  }
}