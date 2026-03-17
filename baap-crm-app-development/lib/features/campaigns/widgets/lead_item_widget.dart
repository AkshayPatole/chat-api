// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/campaign_lead_model.dart';

class LeadItemWidget extends StatelessWidget {
  final CampaignLead lead;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  const LeadItemWidget({
    super.key,
    required this.lead,
    this.onTap,
    this.onCall,
    this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _getCampaignStatusColor().withOpacity(0.2),
                child: Text(
                  "${(lead.firstName?.substring(0, 1) ?? '').toUpperCase()}${(lead.lastName?.substring(0, 1) ?? '').toUpperCase()}"
                          .isNotEmpty
                      ? "${(lead.firstName?.substring(0, 1) ?? '').toUpperCase()}${(lead.lastName?.substring(0, 1) ?? '').toUpperCase()}"
                      : "U",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getCampaignStatusColor(),
                  ),
                ),
              ),

              12.width,

              /// 📄 Lead Info
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Name
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              lead.fullName.trim().isEmpty
                                  ? "Unknown"
                                  : lead.fullName,
                              style: AppTextStyle.largeHeader.copyWith(
                                fontWeight: FontWeight.bold,
                                height: 1,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (lead.campaignStatus != null &&
                              lead.campaignStatus!.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color:
                                    _getCampaignStatusColor().withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _getCampaignStatusColor()
                                      .withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                lead.campaignStatus!.toUpperCase(),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: _getCampaignStatusColor(),
                                ),
                              ),
                            ),
                        ],
                      ),
                      5.height,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            lead.displayPhone.isEmpty
                                ? "No number"
                                : lead.displayPhone,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: onCall,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(
                                    AppImages.phoneIcon,
                                    height: 23,
                                    width: 20,
                                    color: AppColors.textGreyColor,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: onWhatsApp,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  child: SvgPicture.asset(
                                    AppImages.whatAppColorIcon,
                                    height: 23,
                                    width: 20,
                                    color: AppColors.textGreyColor,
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
              ),
            ],
          ),
        ),

        /// Divider
        const Padding(
          padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
          child: Divider(
            color: AppColors.lightGreyColor,
            height: 1,
            thickness: 1,
          ),
        ),
      ],
    );
  }

  Color _getCampaignStatusColor() {
    if (lead.campaignStatus == null || lead.campaignStatus!.isEmpty) {
      return Colors.grey;
    }

    switch (lead.campaignStatus!.toLowerCase()) {
      case 'completed':
      case 'complete':
      case 'success':
      case 'converted':
        return Colors.green;
      case 'pending':
      case 'in_progress':
      case 'processing':
        return Colors.orange;
      case 'failed':
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      case 'new':
      case 'fresh':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
