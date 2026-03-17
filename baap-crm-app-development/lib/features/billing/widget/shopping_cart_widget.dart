// import 'package:baap_crm_app/features/billing/controller/billing_controller.dart';
// import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
// import 'package:baap_crm_app/utils/themes/app_text_style.dart';
// import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../../utils/constants/app_colors.dart';

// class ShoppingCartWidget extends StatelessWidget {
//   final BillingController billingController;
//   final String productImage;
//   final String productName;
//   final String productCompanyName;
//   final double buyingPrice;
//   final double marketPrice;
//   final String currency;
//   final String unitType;
//   final String productId;

//   const ShoppingCartWidget({
//     super.key,
//     required this.billingController,
//     required this.productImage,
//     required this.productName,
//     required this.productCompanyName,
//     required this.buyingPrice,
//     required this.marketPrice,
//     required this.currency,
//     required this.unitType,
//     required this.productId,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<BillingController>(
//       id: billingController.shoppingCardKey,
//       builder: (controller) => Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildHeader(),
//           const Divider(thickness: 1, color: AppColors.textGreyColor),
//           10.height,
//           _buildCartItem(billingController: billingController),
//           const Spacer(),
//           GetBuilder<BillingController>(
//             id: controller.checkoutButtonKey,
//             builder: (controller) => PrimaryElevatedButton(
//               label:
//                   "Checkout $currency ${billingController.checkoutPrice.toStringAsFixed(2)}",
//               onPressed: () {
//                 billingController.onCheckout(productId: productId);
//               },
//             ),
//           ),
//           10.height,
//         ],
//       ).paddingSymmetric(vertical: 10, horizontal: 20),
//     );
//   }

//   Widget _buildHeader() {
//     return Text(
//       "Shopping Cart",
//       style: AppTextStyle.mediumHeader.copyWith(
//         fontSize: 18,
//         fontWeight: FontWeight.w600,
//       ),
//     );
//   }

//   Widget _buildCartItem({required BillingController billingController}) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.white.withOpacity(0.5),
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.textGreyColor.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           _buildProductImage(),
//           12.width,
//           Expanded(child: _buildProductDetails()),
//           8.width,
//           _buildQuantityControls(billingController: billingController),
//         ],
//       ),
//     );
//   }

//   Widget _buildProductImage() {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(10),
//       child: Container(
//         height: 70,
//         width: 70,
//         decoration: BoxDecoration(
//           color: AppColors.skyBlueBackgroundColor.withOpacity(0.05),
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: productImage.isNotEmpty
//             ? Image.network(
//                 productImage,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) =>
//                     _buildImageErrorPlaceholder(),
//                 loadingBuilder: (context, child, loadingProgress) {
//                   if (loadingProgress == null) return child;
//                   return Center(
//                     child: CircularProgressIndicator(
//                       value: loadingProgress.expectedTotalBytes != null
//                           ? loadingProgress.cumulativeBytesLoaded /
//                               loadingProgress.expectedTotalBytes!
//                           : null,
//                       strokeWidth: 2,
//                       color: AppColors.skyBlueBackgroundColor,
//                     ),
//                   );
//                 },
//               )
//             : _buildImageErrorPlaceholder(),
//       ),
//     );
//   }

//   Widget _buildProductDetails() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           productName.isNotEmpty ? productName : "Product Name",
//           style: AppTextStyle.mediumHeader.copyWith(
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//             color: AppColors.black,
//             height: 1,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         2.height,
//         Text(
//           productCompanyName.isNotEmpty ? productCompanyName : "Company Name",
//           style: AppTextStyle.mediumNormalText.copyWith(
//             fontSize: 13,
//             color: AppColors.textGreyColor,
//             height: 1,
//           ),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         8.height,
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildCurrentPrice(),
//             2.height,
//             _buildOriginalPrice(),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildCurrentPrice() {
//     return RichText(
//       text: TextSpan(
//         children: [
//           TextSpan(
//             text: "$currency${buyingPrice.toStringAsFixed(2)}",
//             style: AppTextStyle.mediumHeader.copyWith(
//               fontSize: 16,
//               fontWeight: FontWeight.w700,
//               color: AppColors.skyBlueBackgroundColor,
//               height: 1,
//             ),
//           ),
//           TextSpan(
//             text: ' / $unitType',
//             style: AppTextStyle.mediumNormalText.copyWith(
//               fontSize: 12,
//               color: AppColors.textGreyColor,
//               height: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOriginalPrice() {
//     return RichText(
//       text: TextSpan(
//         children: [
//           TextSpan(
//             text: "$currency${marketPrice.toStringAsFixed(2)}",
//             style: AppTextStyle.mediumHeader.copyWith(
//               fontSize: 14,
//               fontWeight: FontWeight.w800,
//               decoration: TextDecoration.lineThrough,
//               decorationThickness: 1.5,
//               color: AppColors.orangeColor.withOpacity(0.8),
//               height: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuantityControls(
//       {required BillingController billingController}) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         _buildQuantityButton(
//           Icons.add,
//           () {
//             billingController.increaseQuantity();
//           },
//         ),
//         8.height,
//         _buildQuantityDisplay(billingController: billingController),
//         8.height,
//         _buildQuantityButton(
//           Icons.remove,
//           () {
//             billingController.decreaseQuantity();
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildQuantityButton(IconData icon, VoidCallback onPressed) {
//     return GestureDetector(
//       onTap: onPressed,
//       child: Container(
//         height: 28,
//         width: 28,
//         decoration: BoxDecoration(
//           color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(6),
//           border: Border.all(
//             color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         child: Icon(
//           icon,
//           size: 16,
//           color: AppColors.skyBlueBackgroundColor,
//         ),
//       ),
//     );
//   }

//   Widget _buildQuantityDisplay({required BillingController billingController}) {
//     return GetBuilder<BillingController>(
//       id: billingController.quantityKey,
//       builder: (controller) => Container(
//         height: 35,
//         width: 35,
//         decoration: BoxDecoration(
//           color: AppColors.skyBlueBackgroundColor,
//           borderRadius: BorderRadius.circular(8),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
//               blurRadius: 4,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Text(
//             billingController.productQuantity.toString(),
//             style: AppTextStyle.mediumHeader.copyWith(
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//               color: AppColors.white,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildImageErrorPlaceholder() {
//     return Container(
//       height: 70,
//       width: 70,
//       decoration: BoxDecoration(
//         color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Icon(
//         Icons.image_not_supported_outlined,
//         color: AppColors.skyBlueBackgroundColor.withOpacity(0.6),
//         size: 28,
//       ),
//     );
//   }
// }
