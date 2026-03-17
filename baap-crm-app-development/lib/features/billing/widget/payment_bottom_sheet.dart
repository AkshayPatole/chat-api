import 'package:baap_crm_app/features/billing/controller/billing_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/extension/sized_box_extension.dart';

class PaymentBottomSheet extends StatefulWidget {
  final double amount;
  final String? currency;
  final Function(String customerName, String phoneNumber)? onPaymentLinkSend;
  final VoidCallback? onGenerateQRCode;

  const PaymentBottomSheet({
    super.key,
    required this.amount,
    this.currency,
    this.onPaymentLinkSend,
    this.onGenerateQRCode,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  late BillingController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BillingController>();
    controller.customerNameController.addListener(() {
      controller.validateCustomerName();
    });

    controller.phoneNumberController.addListener(() {
      controller.validatePhoneNumber();
    });
    controller.clearPaymentForm();
  }

  @override
  void dispose() {
    controller.customerNameController.removeListener(() {
      controller.validateCustomerName();
    });
    controller.phoneNumberController.removeListener(() {
      controller.validatePhoneNumber();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: GetBuilder<BillingController>(
        id: controller.paymentFormKey,
        builder: (controller) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              24.height,
              _buildAmount(),
              16.height,
              _buildPaymentMethods(),
              24.height,
              _buildCustomerDetails(),
              32.height,
              _buildActionButtons(),
              16.height,
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Checkout',
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Divider(
          color: AppColors.greyTextColor,
        )
      ],
    );
  }

  Widget _buildAmount() {
    final displayCurrency = widget.currency ?? '₹';
    return Column(
      children: [
        Text(
          'Total Amount',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        Text(
          '$displayCurrency${widget.amount.toStringAsFixed(2)}',
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.skyBlueBackgroundColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPaymentOption('CASH'),
        10.width,
        _buildPaymentOption('UPI'),
        10.width,
        _buildPaymentOption('Net Banking'),
      ],
    );
  }

  Widget _buildPaymentOption(String title) {
    final bool isSelected = controller.selectedPaymentMethod == title;

    return GestureDetector(
      onTap: () {
        controller.setPaymentMethod(title);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.skyBlueBackgroundColor
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.skyBlueBackgroundColor
                : AppColors.textGreyColor,
            width: 1,
          ),
        ),
        child: Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isSelected ? Colors.white : AppColors.textGreyColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CUSTOMER DETAILS',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.black.withOpacity(0.7),
            fontWeight: FontWeight.w600,
          ),
        ),
        12.height,
        _buildTextField(
          'Customer Name *',
          controller.customerNameController,
          controller.customerNameError,
          TextInputType.name,
          [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
        ),
        8.height,
        _buildTextField(
          'Phone Number *',
          controller.phoneNumberController,
          controller.phoneNumberError,
          TextInputType.phone,
          [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController textController,
    String? errorText,
    TextInputType keyboardType,
    List<TextInputFormatter>? inputFormatters,
  ) {
    final bool hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: textController,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.greyTextColor.withOpacity(
                0.5,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.grey.withOpacity(0.4),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.grey.withOpacity(0.4),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.skyBlueBackgroundColor,
                width: 1,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        if (hasError) ...[
          4.height,
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              errorText,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: PrimaryElevatedButton(
            label: 'Send Payment Link',
            onPressed: controller.isPaymentFormValid
                ? controller.onPaymentLinkSend
                : null,
          ),
        ),
        // 16.width,
        // Expanded(
        //   child: PrimaryElevatedButton(
        //     label: 'Generate QR Code',
        //     onPressed: controller.selectedPaymentMethod == 'UPI'
        //         ? widget.onGenerateQRCode
        //         : null,
        //   ),
        // ),
      ],
    );
  }
}
