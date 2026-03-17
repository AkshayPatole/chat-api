import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:baap_crm_app/features/home/model/call_model.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/constants/enum_constant.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

class CallsListView extends StatelessWidget {
  final List<CallItem> calls;
  final Function(CallItem call) onCallItemTap;
  final String Function(CallType callType) getCallTypeIcon;
  final String Function(DateTime? timestamp) formatDateTime;
  final Function(CallItem call) handleCallAction;
  final Function(CallItem call) handleWhatsAppAction;
  final Function(CallItem call) handlePersonIconAction;

  const CallsListView({
    super.key,
    required this.calls,
    required this.onCallItemTap,
    required this.getCallTypeIcon,
    required this.formatDateTime,
    required this.handleCallAction,
    required this.handleWhatsAppAction,
    required this.handlePersonIconAction,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: calls.length,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final call = calls[index];
          return InkWell(
            onTap: () => onCallItemTap(call),
            child: CallCard(
              isLead: call.isLead,
              call: call,
              getCallTypeIcon: getCallTypeIcon,
              formatDateTime: formatDateTime,
              handleCallAction: handleCallAction,
              handleWhatsAppAction: handleWhatsAppAction,
              handlePersonIconAction: handlePersonIconAction,
            ),
          );
        },
      ),
    );
  }
}

class CallCard extends StatelessWidget {
  final String? leadId;
  final bool isLead;
  final CallItem call;
  final String Function(CallType callType) getCallTypeIcon;
  final String Function(DateTime? timestamp) formatDateTime;
  final Function(CallItem call) handleCallAction;
  final Function(CallItem call) handleWhatsAppAction;
  final Function(CallItem call) handlePersonIconAction;

  const CallCard({
    super.key,
    required this.call,
    required this.getCallTypeIcon,
    required this.formatDateTime,
    required this.handleCallAction,
    required this.handleWhatsAppAction,
    required this.handlePersonIconAction,
    required this.isLead,
    this.leadId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.black26,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  call.name.isEmpty ? "Unknown" : call.name,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.black,
                    fontSize: 18,
                    height: 1,
                  ),
                ),
                8.height,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      call.phoneNumber
                          .toString()
                          .substring(call.phoneNumber.toString().length - 10),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                        height: 1,
                      ),
                    ),
                    20.width,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(getCallTypeIcon(call.callType)),
                        5.height,
                        Text(
                          formatDateTime(call.timestamp),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                            fontSize: 10,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isLead) ...[
                          InkWell(
                            onTap: () => handlePersonIconAction(call),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              child: SvgPicture.asset(
                                AppImages.personImageIcon,
                                width: 20,
                                height: 20,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.textGreyColor,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ],
                        InkWell(
                          onTap: () => handleCallAction(call),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: SvgPicture.asset(
                              AppImages.phoneIcon,
                              width: 20,
                              height: 20,
                              colorFilter: const ColorFilter.mode(
                                AppColors.textGreyColor,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => handleWhatsAppAction(call),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: SvgPicture.asset(
                              AppImages.whatsAppIcon,
                              width: 20,
                              height: 20,
                              colorFilter: const ColorFilter.mode(
                                AppColors.textGreyColor,
                                BlendMode.srcIn,
                              ),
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
        ],
      ),
    );
  }
}
