import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:flutter/material.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/campaign_lead_model.dart';
import 'package:go_router/go_router.dart';

class LeadDetailsBottomSheet extends StatelessWidget {
  final CampaignLead lead;

  const LeadDetailsBottomSheet({
    super.key,
    required this.lead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header with close button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Lead Details",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileSection(),
                  24.height,
                  _buildContactSection(),
                  if (lead.location != null || lead.dateOfBirth != null) ...[
                    20.height,
                    _buildPersonalSection(),
                  ],
                  if (lead.department != null || lead.source != null) ...[
                    20.height,
                    _buildAdditionalSection(),
                  ],
                  32.height,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.skyBlueBackgroundColor,
            AppColors.skyBlueBackgroundColor.withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.skyBlueBackgroundColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.white,
              child: Text(
                lead.firstName?.substring(0, 1).toUpperCase() ?? "L",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.skyBlueBackgroundColor,
                ),
              ),
            ),
          ),
          20.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${lead.firstName ?? ''} ${lead.lastName ?? ''}"
                          .trim()
                          .isEmpty
                      ? "Unknown Lead"
                      : "${lead.firstName ?? ''} ${lead.lastName ?? ''}".trim(),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
                if (lead.email != null) ...[
                  8.height,
                  Row(
                    children: [
                      const Icon(
                        Icons.email_outlined,
                        size: 16,
                        color: AppColors.white,
                      ),
                      8.width,
                      Expanded(
                        child: Text(
                          lead.email.toString(),
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                // Status Badge
                12.height,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getStatusColor(),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Contact Information", Icons.contact_phone),
        12.height,
        _buildInfoCard([
          _buildDetailRow(
            "Phone",
            "${lead.countryCode} ${lead.phoneNumber}",
            icon: Icons.phone,
            onTap: () => _makeCall(lead.phoneNumber.toString()),
          ),
          if (lead.email != null)
            _buildDetailRow(
              "Email",
              lead.email.toString(),
              icon: Icons.email,      
              onTap: () => _sendEmail(lead.email!),
            ),
        ]),
      ],
    );
  }

  Widget _buildPersonalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Personal Information", Icons.person),
        12.height,
        _buildInfoCard([
          if (lead.location != null)
            _buildDetailRow(
              "Location",
              lead.location!,
              icon: Icons.location_on,
            ),
          // if (lead.dateOfBirth != null)
          //   _buildDetailRow(
          //     "Date of Birth",
          //     DateTimeConversion.formatDateLead(lead.dateOfBirth),
          //     icon: Icons.cake,
          //   ),
        ]),
      ],
    );
  }

  Widget _buildAdditionalSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader("Additional Information", Icons.info),
        12.height,
        _buildInfoCard([
          if (lead.department != null)
            _buildDetailRow(
              "Department",
              lead.department!,
              icon: Icons.business,
            ),
          if (lead.source != null)
            _buildDetailRow(
              "Source",
              lead.sourceName!,
              icon: Icons.source,
            ),
        ]),
      ],
    );
  }
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.skyBlueBackgroundColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: AppColors.skyBlueBackgroundColor,
          ),
        ),
        12.width,
        Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: AppColors.black,
              ),
              12.width,
            ],
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                  fontSize: 14,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade800,
                  fontSize: 14,
                ),
              ),
            ),
            if (onTap != null) ...[
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey.shade400,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Helper methods for status
  Color _getStatusColor() {
    if (lead.status == null) return Colors.orange;
    if (lead.status!.toLowerCase().contains("convert")) return Colors.green;
    return AppColors.white;
  }

  String _getStatusText() {
    if (lead.status == null) return "Pending";
    if (lead.status!.toLowerCase().contains("convert")) return "Converted";
    return "Contacted";
  }

  // Helper methods for actions
  void _makeCall(String phoneNumber) async {
  }

  // ignore: unused_element
  void _openWhatsApp(String phoneNumber) async {
  }

  void _sendEmail(String email) async {
  }
}