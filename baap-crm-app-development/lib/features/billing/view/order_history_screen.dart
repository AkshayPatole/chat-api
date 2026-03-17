import 'package:baap_crm_app/features/billing/controller/billing_controller.dart';
import 'package:baap_crm_app/features/billing/model/get_all_order_history_model.dart';
import 'package:baap_crm_app/features/home/widget/call_list_shimmer_effect.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/extension/sized_box_extension.dart';
import '../../lead/widget/data_not_found_widget.dart';
import '../widget/product_shimmer.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late BillingController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BillingController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.orderHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      left: false,
      right: false,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.skyBlueBackgroundColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Order History',
            style: AppTextStyle.mediumHeader.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: GetBuilder<BillingController>(
                id: controller.orderHistoryListKey,
                builder: (_) {
                  if (controller.isOrderHistoryLoading) {
                    return const Center(child: ProductShimmer());
                  }

                  final data = controller.orderHistoryResponse?.data ?? [];
                  if (data.isEmpty) {
                    return const DataNotFoundWidget();
                  }

                  final flattened = _flattenItems(data);

                  return RefreshIndicator(
                    color: AppColors.skyBlueBackgroundColor,
                    onRefresh: () async {
                      await controller.orderHistory();
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount: flattened.length,
                      separatorBuilder: (_, __) => 12.height,
                      itemBuilder: (context, index) {
                        final item = flattened[index];
                        return _historyItemCard(item);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_OrderItemVM> _flattenItems(List<Datum> orders) {
    final List<_OrderItemVM> out = [];
    for (final order in orders) {
      final currency = order.currency ?? '';
      for (final item in order.orderItems ?? []) {
        final String name = item.product?.name ?? '--';
        final int qty = item.quantity ?? 0;
        final String unitPrice = item.unitPrice ?? '0';
        final String totalAmount = item.totalAmount ?? unitPrice;
        String? mediaUrl;
        if (item.product?.media != null && item.product!.media!.isNotEmpty) {
          final firstMedia = item.product!.media!.first;
          mediaUrl =
              (firstMedia.mediaUrl != null && firstMedia.mediaUrl!.isNotEmpty)
                  ? firstMedia.mediaUrl
                  : (firstMedia.thumbnailUrl is String &&
                          (firstMedia.thumbnailUrl as String).isNotEmpty
                      ? firstMedia.thumbnailUrl as String
                      : null);
        }
        out.add(
          _OrderItemVM(
            productName: name,
            quantity: qty,
            currency: currency,
            unitPrice: unitPrice,
            totalAmount: totalAmount,
            imageUrl: mediaUrl,
            orderStatus: order.orderStatus ?? '',
            orderId: order.orderId ?? '',
            orderDate: order.orderDate ?? '',
          ),
        );
      }
    }
    return out;
  }

  Widget _historyItemCard(_OrderItemVM item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _productImage(item.imageUrl),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 15,
                          color: AppColors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _statusChip(item.orderStatus),
                  ],
                ),
                6.height,
                Row(
                  children: [
                    Text(
                      'Qty: ${item.quantity}',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 15,
                        color: AppColors.textGreyColor,
                      ),
                    ),
                  ],
                ),
                8.height,
                Text(
                  '${item.currency} ${item.totalAmount}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 15,
                    color: AppColors.skyBlueBackgroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                6.height,
                Text(
                  DateTimeConversion.formatShiftLogsDate(item.orderDate),
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          ),
          12.width,
        ],
      ).paddingAll(12),
    );
  }

  Widget _productImage(String? imageUrl) {
    return SizedBox(
      height: 60,
      width: 60,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              )
            : Container(
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                child: Icon(
                  Icons.hide_image,
                  color: AppColors.skyBlueBackgroundColor.withOpacity(0.9),
                  size: 28,
                ),
              ),
      ),
    );
  }

  Widget _statusChip(String status) {
    if (status.isEmpty) return const SizedBox.shrink();
    Color bg = AppColors.skyBlueBackgroundColor.withOpacity(0.1);
    Color fg = AppColors.skyBlueBackgroundColor;
    if (status.toLowerCase() == 'paid' || status.toLowerCase() == 'success') {
      bg = Colors.green.withOpacity(0.1);
      fg = Colors.green;
    } else if (status.toLowerCase() == 'failed' ||
        status.toLowerCase() == 'cancelled') {
      bg = Colors.red.withOpacity(0.1);
      fg = Colors.red;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: AppTextStyle.mediumNormalText.copyWith(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
    );
  }
}

class _OrderItemVM {
  final String productName;
  final int quantity;
  final String currency;
  final String unitPrice;
  final String totalAmount;
  final String? imageUrl;
  final String orderStatus;
  final String orderId;
  final String orderDate;

  _OrderItemVM({
    required this.productName,
    required this.quantity,
    required this.currency,
    required this.unitPrice,
    required this.totalAmount,
    required this.imageUrl,
    required this.orderStatus,
    required this.orderId,
    required this.orderDate,
  });
}
