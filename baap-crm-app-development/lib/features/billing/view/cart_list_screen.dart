import 'package:baap_crm_app/features/home/widget/call_list_shimmer_effect.dart';
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../controller/billing_controller.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../model/get_all_cart_model.dart';
import 'package:flutter/material.dart' as material show Image;

import '../widget/product_shimmer.dart';

class CartListScreen extends StatefulWidget {
  final String productId;
  final String currencyType;
  const CartListScreen(
      {super.key, required this.productId, required this.currencyType});

  @override
  State<CartListScreen> createState() => _CartListScreenState();
}

class _CartListScreenState extends State<CartListScreen> {
  late BillingController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BillingController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllCarts();
      controller.initializeCartQuantities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      right: false,
      left: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: AppColors.skyBlueBackgroundColor,
          elevation: 0,
          title: Text(
            'My Cart',
            style: AppTextStyle.mediumHeader.copyWith(
              color: Colors.white,
              fontSize: 20,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ),
        body: GetBuilder<BillingController>(
          id: controller.cartListKey,
          builder: (controller) {
            if (controller.isCartLoading) {
              return const Center(
                child: ProductShimmer(),
              );
            }
            return Column(
              children: [
                Expanded(
                  child: _buildCartList(controller),
                ),
                _buildBottomSection(controller),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCartList(BillingController controller) {
    final carts = controller.cartResponse?.data ?? [];
    final isEmpty = carts.isEmpty ||
        carts.every((cart) => cart.items == null || cart.items!.isEmpty);

    return RefreshIndicator(
      onRefresh: () async {
        await controller.getAllCarts();
      },
      color: AppColors.skyBlueBackgroundColor,
      child: isEmpty
          ? const DataNotFoundWidget()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: carts.length,
              itemBuilder: (context, cartIndex) {
                final cart = carts[cartIndex];
                return Column(
                  children: cart.items?.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildCartItem(item, controller),
                        );
                      }).toList() ??
                      [],
                );
              },
            ),
    );
  }

  Widget _buildCartItem(Item item, BillingController controller) {
    final String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildProductImage((item.product?.images?.isNotEmpty == true)
              ? item.product!.images!.first.mediaUrl ?? ""
              : ""),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product?.productName ?? '',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                4.height,
                Text(
                  '${widget.currencyType} ${item.product?.variant?.regularPrice ?? 'N/A'}',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.skyBlueBackgroundColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                4.height,
                Text(
                  'Quantity: ${item.quantity ?? 1}',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              if ((item.cartItemId ?? '').isEmpty) return;
              _showDeleteConfirmationBottomSheet(
                context,
                onConfirm: () async {
                  await controller.deleteCart(
                    clientId: clientId,
                    cartItemId: item.cartItemId!,
                  );
                  if (mounted) Navigator.pop(context);
                },
              );
            },
            icon: Icon(
              Icons.delete_outline,
              size: 24,
              color: Colors.red.shade400,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationBottomSheet(
    BuildContext context, {
    required VoidCallback onConfirm,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(26.0),
              topRight: Radius.circular(26.0),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 16.0,
                horizontal: 12.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  8.height,
                  Container(
                    height: 8.0,
                    width: MediaQuery.sizeOf(context).width * 0.1,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.0),
                      color: const Color(0xffEEEEEE),
                    ),
                  ),
                  16.height,
                  Text(
                    'Delete Confirmation',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: const Color(0xff333333),
                      fontWeight: FontWeight.w600,
                      fontSize: 16.0,
                      fontFamily: AppTextStyle.fontFamily,
                    ),
                  ),
                  16.height,
                  Text(
                    'Are you sure you want to delete this item from the cart? This action cannot be undone.',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: const Color(0xff666666),
                      fontSize: 14.0,
                      fontFamily: AppTextStyle.fontFamily,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  16.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PrimaryOutlinedButton(
                          borderColor: AppColors.skyBlueBackgroundColor,
                          label: 'No',
                          textColor: AppColors.skyBlueBackgroundColor,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: PrimaryElevatedButton(
                          label: 'Yes',
                          onPressed: onConfirm,
                        ),
                      ),
                    ],
                  ),
                  16.height,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductImage(String imageUrl) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: imageUrl.isNotEmpty
            ? material.Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildImageErrorPlaceholder(),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      strokeWidth: 2,
                      color: AppColors.skyBlueBackgroundColor,
                    ),
                  );
                },
              )
            : _buildImageErrorPlaceholder(),
      ),
    );
  }

  Widget _buildImageErrorPlaceholder() {
    return Container(
      height: 70,
      width: 70,
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.6),
        size: 28,
      ),
    );
  }

  Widget _buildBottomSection(BillingController controller) {
    return GetBuilder<BillingController>(
        id: controller.cartTotalKey,
        builder: (controller) {
          // Compute total amount from API-provided totals if available; otherwise, fallback to summing item prices.
          final carts = controller.cartResponse?.data ?? [];
          final int modelTotal =
              carts.fold(0, (sum, cart) => sum + (cart.totalPrice ?? 0));
          double computedFallbackTotal = 0;
          for (final cart in carts) {
            for (final item in cart.items ?? []) {
              final double price =
                  (item.product?.variant?.buyingPrice ?? 0).toDouble();
              final int quantity = item.quantity ?? 1;
              computedFallbackTotal += price * quantity;
            }
          }
          final double totalAmount =
              modelTotal > 0 ? modelTotal.toDouble() : computedFallbackTotal;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 16,
                        color: AppColors.black,
                      ),
                    ),
                    Text(
                      '${widget.currencyType} ${totalAmount.toStringAsFixed(2)}',
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.skyBlueBackgroundColor,
                      ),
                    ),
                  ],
                ),
                16.height,
                SizedBox(
                  width: double.infinity,
                  child: PrimaryElevatedButton(
                    label: 'Proceed to Checkout',
                    onPressed: () async {
                      // Ensure amount used in payment equals the displayed cart total
                      controller.checkoutPrice = totalAmount;

                      // Use existing cartId from the fetched carts; fallback to controller.currentCartId
                      final String? cartId =
                          (controller.cartResponse?.data?.isNotEmpty ?? false)
                              ? controller.cartResponse!.data!.first.cartId
                              : controller.currentCartId;

                      if (cartId == null || cartId.isEmpty) {
                        return;
                      }

                      final orderResponse = await controller.createOrder(
                        productId: widget.productId,
                        quantity: 1,
                        productVariantId:
                            controller.selectedVariantId.isNotEmpty
                                ? controller.selectedVariantId
                                : null,
                        cartId: cartId,
                      );

                      if (orderResponse != null) {
                        controller.myCartCheckout(
                          productId: widget.productId,
                          currency: widget.currencyType,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        });
  }
}
