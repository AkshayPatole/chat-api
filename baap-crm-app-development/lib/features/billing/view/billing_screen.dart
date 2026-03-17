import 'package:baap_crm_app/features/billing/controller/billing_controller.dart';
import 'package:baap_crm_app/features/billing/widget/product_shimmer.dart';
import 'package:baap_crm_app/features/home/widget/header_widget.dart';
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../profile/controller/theme_controller.dart';
import '../model/get_product_model.dart';

class ProductScreen extends StatefulWidget with ExitAppMixin {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  BillingController controller = Get.find();

  @override
  void initState() {
    super.initState();
    controller = Get.find<BillingController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getProducts();
      controller.getProductCategories();
      controller.getAllCarts();
    });
  }

  @override
  void dispose() {
    // Clear search when leaving the screen
    controller.clearSearch();
    super.dispose();
  }

  // Refresh function for the RefreshIndicator
  Future<void> _refreshProducts() async {
    await controller.getProducts(
      productName: controller.searchProductName,
      categoryId: controller.selectedCategoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (didPop) return;

          final shouldExit = await widget.handleBackPress(context);
          if (shouldExit && context.mounted) {
            // The app will exit automatically from the mixin
            return;
          }
        },
        child: SafeArea(
          bottom: true,
          top: false,
          left: false,
          right: false,
          child: Scaffold(
            body: Stack(
              children: [
                Column(
                  children: [
                    _buildHeaderSection(controller: controller),
                    _buildProductListHeader(controller: controller),
                    3.height,
                    GetBuilder<BillingController>(
                      id: controller.filterKey,
                      builder: (controller) => controller.showFilters
                          ? _buildFilterRow(controller: controller)
                          : 0.height,
                    ),
                    Expanded(
                        child: _buildProductListView(controller: controller)),
                    65.height,
                  ],
                ),
                Positioned(
                  bottom: 0,
                  child: SafeArea(
                    child: SvgPicture.asset(
                      AppImages.skyBlueBackgroundImage,
                      width: MediaQuery.of(context).size.width,
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: BottomNavBar(),
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildFilterRow({required BillingController controller}) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: controller.filterOptions.length,
        itemBuilder: (context, index) {
          final option = controller.filterOptions[index];
          final isSelected = controller.isFilterSelected(option);

          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => controller.applyFilter(option),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.skyBlueBackgroundColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.skyBlueBackgroundColor
                        : AppColors.textGreyColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    option,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color:
                          isSelected ? Colors.white : AppColors.textGreyColor,
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ).paddingSymmetric(vertical: 10, horizontal: 20);
  }

  Widget _buildHeaderSection({required BillingController controller}) {
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();
    return GetBuilder<ThemeController>(
      id: themeController.themeId,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.skyBlueBackgroundColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              20.height,
              const HeaderWidget(
                title: "BILLING",
                description: "Build your cart on the fly",
              ),
              _buildSearchAndCartRow(controller: controller),
              10.height,
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchAndCartRow({required BillingController controller}) {
    return Row(
      children: [
        Expanded(
          child: _buildProductSearchField(controller: controller),
        ),
        10.width,
        _buildCartIconButton(controller: controller),
        10.width,
        _orderHistoryButton(controller: controller),
      ],
    ).paddingSymmetric(horizontal: 20);
  }

  Widget _buildProductSearchField({required BillingController controller}) {
    return TitleTextFormField(
      controller: controller.productSearchController,
      onChanged: controller.searchProduct,
      prefixIcon: SvgPicture.asset(
        AppImages.searchIcon,
        color: AppColors.white,
        height: 10,
      ).paddingSymmetric(vertical: 12),
      usertextStyle: AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.white,
      ),
      hintStyle: AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.white,
      ),
      cursorColor: AppColors.white,
      hintText: "Search a product",
      borderColor: AppColors.transparent,
      filled: true,
      fillColor: AppColors.white.withOpacity(0.1),
    );
  }

  Widget _buildCartIconButton({required BillingController controller}) {
    return GetBuilder<BillingController>(
      id: controller.cartIconKey,
      builder: (controller) => Stack(
        children: [
          InkWell(
            onTap: controller.onCartIconTap,
            child: Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                AppImages.cartIcon,
                color: AppColors.white,
              ).paddingAll(15),
            ),
          ),
          if (controller.cartItemCount > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${controller.cartItemCount}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: Colors.black,
                    fontSize: 12,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductListHeader({required BillingController controller}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Text(
            "Product List",
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.black,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          _buildBarcodeScannerButton(controller: controller),
          10.width,
          _buildFilterButton(controller: controller),
        ],
      ).paddingSymmetric(horizontal: 20, vertical: 10),
    );
  }

  Widget _buildBarcodeScannerButton({required BillingController controller}) {
    final ThemeController themeController = Get.put(ThemeController());

    return GetBuilder<ThemeController>(
      id: themeController.themeId,
      builder: (themeController) => InkWell(
        onTap: controller.onBarcodeScannerTap,
        child: SvgPicture.asset(
          AppImages.barcodeScannerIcon,
          color: AppColors.skyBlueBackgroundColor,
        ),
      ),
    );
  }

  Widget _buildFilterButton({required BillingController controller}) {
    final ThemeController themeController = Get.put(ThemeController());
    return GetBuilder<ThemeController>(
      id: themeController.themeId,
      builder: (themeController) => GetBuilder<BillingController>(
        id: controller.filterKey,
        builder: (controller) => InkWell(
          onTap: controller.toggleFilters,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: controller.showFilters
                  ? AppColors.skyBlueBackgroundColor.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SvgPicture.asset(
              AppImages.filterIcon,
              color: AppColors.skyBlueBackgroundColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductListView({required BillingController controller}) {
    return GetBuilder<BillingController>(
      id: controller.productListKey,
      builder: (controller) => RefreshIndicator(
        color: AppColors.skyBlueBackgroundColor,
        onRefresh: _refreshProducts, // Use the updated method
        child: controller.productLoading
            ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: const [
                Center(child: ProductShimmer()),
              ],
            )
            : (controller.getProductResponse?.data?.isEmpty ?? true)
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: const [
                      Center(child: DataNotFoundWidget()),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: controller.getProductResponse?.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      final Datum? product =
                          controller.getProductResponse?.data?[index];
                      if (product == null) return const SizedBox.shrink();
                      final String productName = product.name ?? "--";
                      final String model = product.model ?? "--";
                      final int buyingPrice =
                          product.productVariants?.isNotEmpty == true
                              ? product.productVariants!.first.regularPrice ??
                                  00
                              : 00;
                      final int marketPrice =
                          product.productVariants?.isNotEmpty == true
                              ? product.productVariants!.first.marketPrice ?? 00
                              : 00;
                      final String productImage =
                          (product.media != null && product.media!.isNotEmpty)
                              ? product.media![0].mediaUrl ?? ''
                              : '';
                      final String unitType = product
                              .productVariants!.isNotEmpty
                          ? product.productVariants!.first.unitOfMeasure ?? "--"
                          : "--";
                      final String currency =
                          product.productVariants!.isNotEmpty
                              ? product.productVariants!.first.currency ?? "--"
                              : "--";

                      return _buildProductListItem(
                        controller: controller,
                        productName: productName,
                        model: model,
                        buyingPrice: buyingPrice.toDouble(),
                        marketPrice: marketPrice.toDouble(),
                        productImage: productImage,
                        index: index,
                        productId: product.productId ?? "",
                        unitType: unitType,
                        currency: currency,
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildProductListItem({
    required BillingController controller,
    required String productName,
    required String model,
    required double buyingPrice,
    required double marketPrice,
    required int index,
    required String productId,
    String? productImage,
    String? unitType,
    required String currency,
  }) {
    return _buildProductCard(
      controller: controller,
      productName: productName,
      companyName: model,
      price: buyingPrice.toStringAsFixed(2).toString(),
      unitType: unitType ?? "--",
      marketPrice: marketPrice.toStringAsFixed(2).toString(),
      productImage: productImage,
      onTap: () {
        controller.productQuantity = 1;
        LocalStorageKeyStrings.appNavKey.currentContext?.push(
          AppRouter.productDetail,
          extra: {
            'productId': productId,
            'productName': productName,
            'productCompanyName': model,
            'productImage': productImage ?? '',
            'buyingPrice': buyingPrice,
            'marketPrice': marketPrice,
            'currencyType': currency,
            'unitType': unitType ?? '',
          },
        );
      },
      currency: currency,
    ).paddingOnly(left: 20);
  }

  Widget _buildProductCard({
    required BillingController controller,
    required String productName,
    required String companyName,
    required String price,
    required String unitType,
    required String marketPrice,
    double? discountPercentage,
    String? productImage,
    VoidCallback? onTap,
    required String currency,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, right: 20),
      padding: const EdgeInsets.all(16),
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
        border: Border.all(
          color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            _buildProductImage(productImage: productImage),
            16.width,
            Expanded(
              child: _buildProductDetails(
                controller: controller,
                productName: productName,
                companyName: companyName,
                price: price,
                unitType: unitType,
                marketPrice: marketPrice,
                currency: currency,
              ),
            ),
            _buildProductCardActions(
                controller: controller, discountPercentage: discountPercentage),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage({String? productImage}) {
    return Container(
      height: 60,
      width: 60,
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        // border: Border.all(
        //   color: AppColors.skyBlueBackgroundColor.withOpacity(0.2),
        //   width: 1,
        // ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: _buildProductImageContent(productImage: productImage),
      ),
    );
  }

  Widget _buildProductImageContent({String? productImage}) {
    if (productImage != null && productImage.isNotEmpty) {
      return Image.network(
        productImage,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: AppColors.skyBlueBackgroundColor,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _buildImageErrorPlaceholder(),
      );
    }
    return _buildImagePlaceholder();
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
      child: Icon(
        Icons.hide_image,
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.9),
        size: 28,
      ),
    );
  }

  Widget _buildImageErrorPlaceholder() {
    return Container(
      color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.5),
        size: 24,
      ),
    );
  }

  Widget _buildProductDetails({
    required BillingController controller,
    required String productName,
    required String companyName,
    required String price,
    required String unitType,
    required String marketPrice,
    required String currency,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProductName(productName: productName),
        _buildCompanyName(companyName: companyName),
        8.height,
        _buildPriceSection(
          controller: controller,
          price: price,
          unitType: unitType,
          marketPrice: marketPrice,
          currency: currency,
        ),
      ],
    );
  }

  Widget _buildProductName({required String productName}) {
    return Text(
      productName,
      style: AppTextStyle.mediumHeader.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.black,
        height: 1,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildCompanyName({required String companyName}) {
    return Text(
      companyName,
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 13,
        color: AppColors.textGreyColor,
        height: 1,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPriceSection({
    required BillingController controller,
    required String price,
    required String unitType,
    required String marketPrice,
    required String currency,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCurrentPriceText(
            price: price, unitType: unitType, currency: currency),
        if (controller.shouldShowMarketPrice(marketPrice))
          _buildMarketPriceText(marketPrice: marketPrice, currency: currency),
      ],
    );
  }

  Widget _buildCurrentPriceText(
      {required String price,
      required String unitType,
      required String currency}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "$currency $price",
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.skyBlueBackgroundColor,
              height: 1,
            ),
          ),
          TextSpan(
            text: '/$unitType',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketPriceText(
      {required String marketPrice, required String currency}) {
    return Text(
      "$currency $marketPrice",
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 13,
        color: AppColors.orangeColor.withOpacity(0.8),
        decoration: TextDecoration.lineThrough,
        decorationColor: AppColors.orangeColor.withOpacity(0.8),
        decorationThickness: 2,
        height: 1,
      ),
    );
  }

  Widget _buildProductCardActions({
    required BillingController controller,
    double? discountPercentage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (controller.shouldShowDiscountBadge(discountPercentage)) ...[
          _buildDiscountBadge(discountPercentage: discountPercentage!),
          8.height,
        ],
        _buildNavigationArrow(),
      ],
    );
  }

  Widget _buildDiscountBadge({required double discountPercentage}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          colors: [
            AppColors.orangeColor,
            AppColors.orangeColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.orangeColor.withOpacity(0.3),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        "${discountPercentage.toInt()}% OFF",
        style: AppTextStyle.mediumHeader.copyWith(
          height: 1,
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildNavigationArrow() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SvgPicture.asset(
        AppImages.rightArrowIcon,
        height: 16,
        width: 16,
        color: AppColors.skyBlueBackgroundColor,
      ),
    );
  }

  _orderHistoryButton({required BillingController controller}) {
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push(AppRouter.orderHistoryScreen);
      },
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              'History',
              style: AppTextStyle.mediumHeader.copyWith(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
