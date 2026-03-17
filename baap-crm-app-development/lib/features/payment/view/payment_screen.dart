import 'package:baap_crm_app/features/bottom_nav_bar/bottom_nav_bar.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../controller/payment_controller.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GetBuilder<PaymentController>(
            id: PaymentController.builderId,
            builder: (controller) {
              return Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: _buildPaymentContent(controller),
                  ),
                  70.height,
                ],
              );
            },
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            right: 50,
            child: BottomNavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor,
      ),
    );
  }

  Widget _buildPaymentContent(PaymentController controller) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            20.height,
            _buildQRSection(controller),
            20.height,
            _buildPaymentDescription(),
            10.height,
            _buildBillNumber(),
            20.height,
            const Divider(
              height: 0.5,
            ),
            20.height,
            _buildAmountSection(),
            30.height,
            _buildDescription(controller),
            20.height,
            const Divider(
              height: 0.5,
            ),
            20.height,
            _buildActionButtons(controller),
          ],
        ),
      ),
    );
  }

  Widget _buildQRSection(PaymentController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: QrImageView(
        data: controller.qrData.isNotEmpty
            ? controller.qrData
            : 'default_payment_data',
        size: 180,
        backgroundColor: Colors.white,
      ),
    );
  }

  Widget _buildPaymentDescription() {
    return Text(
      'Bill No / Invoice No / Customer Name',
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 16,
        color: AppColors.textGreyColor,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildBillNumber() {
    return Text(
      "1394",
      style: AppTextStyle.largeHeader.copyWith(),
    );
  }

  Widget _buildAmountSection() {
    return Column(
      children: [
        Text(
          'Enter Amout To Receive',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16,
            color: AppColors.textGreyColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        15.height,
        Text(
          '83,847',
          style: AppTextStyle.largeHeader.copyWith(
            fontSize: 50,
            color: AppColors.skyBlueBackgroundColor,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(PaymentController controller) {
    return Column(
      children: [
        Text(
          "What is this amount For?",
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16,
            color: AppColors.textGreyColor,
            fontWeight: FontWeight.w500,
            height: 1,
          ),
          textAlign: TextAlign.center,
        ),
        20.height,
        Text(
          "Payment Against Bill No 10",
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 16,
            height: 1,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActionButtons(PaymentController controller) {
    return Row(
      children: [
        Expanded(
          child: PrimaryOutlinedButton(
            borderRadius: 20,
            height: 60,
            label: "Generate QR Code",
            fontSize: 16,
            onPressed: () {
              // controller.generateQRCode();
            },
            buttonColor: AppColors.skyBlueBackgroundColor,
            textColor: AppColors.white,
            borderColor: AppColors.skyBlueBackgroundColor,
          ),
        ),
        15.width,
        Expanded(
          child: PrimaryOutlinedButton(
            borderRadius: 20,
            height: 60,
            label: "Send Payment Link",
            fontSize: 16,
            onPressed: () {
              // controller.sendPaymentLink();
            },
            buttonColor: AppColors.skyBlueBackgroundColor,
            textColor: AppColors.white,
            borderColor: AppColors.skyBlueBackgroundColor,
          ),
        ),
      ],
    );
  }
}
