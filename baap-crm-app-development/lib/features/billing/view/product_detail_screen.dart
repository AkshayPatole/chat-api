import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/billing_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final String productName;
  final String productCompanyName;
  final String productImage;
  final double buyingPrice;
  final double marketPrice;
  final String currencyType;
  final String unitType;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.productName,
    required this.productCompanyName,
    required this.productImage,
    required this.buyingPrice,
    required this.marketPrice,
    required this.currencyType,
    required this.unitType,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with TickerProviderStateMixin {
  late BillingController controller;
  int currentImageIndex = 0;
  int quantity = 1;
  String? selectedSize;
  String? selectedColor;
  String? selectedVariantId;
  PageController imageController = PageController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    controller = Get.find<BillingController>();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getProductsById(productId: widget.productId);
      _animationController.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    syncQuantityWithController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    imageController.dispose();
    super.dispose();
  }

  // Helper method to get current price based on selected variant
  double get currentPrice {
    if (selectedVariantId != null) {
      final product = controller.getProductByIdModel?.data;
      final variants = product?.variants ?? [];
      final selectedVariant = variants.firstWhere(
        (v) => v.productVariantId == selectedVariantId,
        orElse: () => variants.first,
      );
      return (selectedVariant.regularPrice ?? widget.buyingPrice).toDouble();
    }
    return widget.buyingPrice;
  }
  String get currentCurrency {
    if (selectedVariantId != null) {
      final product = controller.getProductByIdModel?.data;
      final variants = product?.variants ?? [];
      final selectedVariant = variants.firstWhere(
        (v) => v.productVariantId == selectedVariantId,
        orElse: () => variants.first,
      );
      return selectedVariant.currency ?? widget.currencyType;
    }
    return widget.currencyType;
  }

  // Method to sync quantity with controller
  void syncQuantityWithController() {
    if (quantity != controller.productQuantity) {
      setState(() {
        quantity = controller.productQuantity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      left: false,
      right: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    children: [
                      _buildImageSlider(),
                      _buildProductContent(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 10,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.skyBlueBackgroundColor,
      elevation: 0,
      leading: IconButton(
        icon:
            const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => context.pop(),
      ),
      title: Text(
        widget.productName,
        style: AppTextStyle.largeNormalText.copyWith(
          color: Colors.white,
          fontSize: 24,
        ),
      ),
    );
  }

  Widget _buildImageSlider() {
    return GetBuilder<BillingController>(
      id: controller.productDetailKey,
      builder: (controller) {
        final product = controller.getProductByIdModel?.data;
        final mediaList = product?.media ?? [];
        List<String> allImages = [];
        allImages.addAll(mediaList
            .map((media) => media.mediaUrl ?? '')
            .where((url) => url.isNotEmpty));
        if (allImages.isEmpty && widget.productImage.isNotEmpty) {
          allImages.add(widget.productImage);
        }

        // If still no images, add empty string for placeholder
        if (allImages.isEmpty) {
          allImages.add('');
        }

        final bool hasRealImage = allImages.any((url) => url.isNotEmpty);

        // FIXED: Reset image index when new data loads
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (currentImageIndex >= allImages.length) {
            setState(() {
              currentImageIndex = 0;
            });
            // Reset page controller to first image
            if (imageController.hasClients) {
              imageController.animateToPage(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          }
        });
        return Container(
          height: hasRealImage ? 300 : 140,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Stack(
            children: [
              PageView.builder(
                controller: imageController,
                onPageChanged: (index) {
                  setState(() {
                    currentImageIndex = index;
                  });
                },
                itemCount: allImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(16),
                      ),
                      child: _buildImageWidget(allImages[index]),
                    ),
                  );
                },
              ),
              if (allImages.length > 1) _buildImageIndicators(allImages.length),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageWidget(String imageUrl) {
    if (imageUrl.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(children: [
          Icon(
            Icons.image_outlined,
            size: 40,
            color: AppColors.skyBlueBackgroundColor.withOpacity(0.6),
          ),
          Text(
            'No Image Available',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.skyBlueBackgroundColor.withOpacity(0.8),
            ),
          ),
        ]),
      );
    }

    return Hero(
      tag: 'product_image_$imageUrl',
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                    AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: AppColors.skyBlueBackgroundColor,
                      strokeWidth: 3,
                    ),
                    15.height,
                    Text(
                      'Loading image...',
                      style: AppTextStyle.mediumHeader
                          .copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.red.withOpacity(0.1),
                    Colors.red.withOpacity(0.2),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.broken_image_outlined,
                      size: 80,
                      color: Colors.red.withOpacity(0.6),
                    ),
                    15.height,
                    Text(
                      'Failed to load image',
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 16,
                        color: Colors.red.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageIndicators(int imageCount) {
    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          imageCount,
          (index) => AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: currentImageIndex == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: currentImageIndex == index
                  ? AppColors.skyBlueBackgroundColor
                  : Colors.white.withOpacity(0.7),
              boxShadow: currentImageIndex == index
                  ? [
                      BoxShadow(
                        color:
                            AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductContent() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductHeader(),
            12.height,
            _buildPriceSection(),
            12.height,
            _buildVariantSelection(),
            12.height,
            _buildQuantitySection(),
            12.height,
            _buildDescription(),
            // const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProductHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.productName,
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 28,
                  color: AppColors.black,
                  height: 1.2,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.business,
                    size: 14,
                    color: AppColors.skyBlueBackgroundColor,
                  ),
                  4.width,
                  Text(
                    widget.productCompanyName,
                    style: AppTextStyle.mediumHeader.copyWith(
                      fontSize: 12,
                      color: AppColors.skyBlueBackgroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        8.height,
        Row(
          children: [
            const Icon(
              Icons.verified,
              size: 16,
              color: Colors.green,
            ),
            const SizedBox(width: 4),
            Text(
              'Verified Product',
              style: AppTextStyle.mediumHeader.copyWith(
                fontSize: 14,
                color: Colors.green.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.orangeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Per ${widget.unitType}',
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 12,
                  color: AppColors.orangeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    final discount = widget.marketPrice > currentPrice
        ? (((widget.marketPrice - currentPrice) / widget.marketPrice) * 100)
            .toInt()
        : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.skyBlueBackgroundColor.withOpacity(0.05),
            AppColors.skyBlueBackgroundColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$currentCurrency: ',
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 20,
                  color: AppColors.skyBlueBackgroundColor,
                ),
              ),
              Text(
                currentPrice.toStringAsFixed(0),
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 25,
                  color: AppColors.skyBlueBackgroundColor,
                  height: 1,
                ),
              ),
              if (currentPrice != currentPrice.toInt())
                Text(
                  '.${currentPrice.toStringAsFixed(2).split('.')[1]}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.skyBlueBackgroundColor,
                  ),
                ),
            ],
          ),
          if (discount > 0) ...[
            8.height,
            Row(
              children: [
                Text(
                  '$currentCurrency ${widget.marketPrice.toStringAsFixed(2)}',
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 18,
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                12.width,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.orangeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$discount% OFF',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            8.height,
            Text(
              'You save $currentCurrency ${(widget.marketPrice - currentPrice).toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.green.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVariantSelection() {
    return GetBuilder<BillingController>(
      id: controller.descriptionId,
      builder: (controller) {
        final product = controller.getProductByIdModel?.data;
        final variants = product?.variants ?? [];

        if (variants.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade600),
                12.width,
                Expanded(
                  child: Text(
                    'This product has no variants available',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available Variants',
              style: AppTextStyle.mediumHeader.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
            16.height,
            GridView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: variants.length,
              itemBuilder: (context, index) {
                final variant = variants[index];
                final isSelected =
                    selectedVariantId == variant.productVariantId;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedVariantId = variant.productVariantId;
                      selectedSize = variant.size;
                      selectedColor = variant.color;
                    });
                    controller.selectVariant(
                      variantId: variant.productVariantId ?? '',
                      size: variant.size ?? '',
                      color: variant.color ?? '',
                      index: index,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.skyBlueBackgroundColor
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.skyBlueBackgroundColor
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.skyBlueBackgroundColor
                                    .withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (variant.size?.isNotEmpty == true) ...[
                                Text(
                                  'Size: ${variant.size}',
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                4.height
                              ],
                              if (variant.color?.isNotEmpty == true) ...[
                                Text(
                                  'Color: ${variant.color}',
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white70
                                        : Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Spacer(),
                              ],
                              Text(
                                '${variant.currency ?? currentCurrency} ${variant.regularPrice ?? 0}',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.skyBlueBackgroundColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuantitySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quantity',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          10.height,
          Row(
            children: [
              _buildQuantityButton(
                Icons.remove,
                () {
                  if (quantity > 1) {
                    setState(() => quantity--);
                    controller.decreaseQuantity();
                    syncQuantityWithController();
                  }
                },
                quantity == 1,
              ),
              20.width,
              Container(
                width: 20 + ('$quantity'.length * 10).toDouble(),
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.skyBlueBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$quantity',
                    style: AppTextStyle.smallNormalText.copyWith(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              20.width,
              _buildQuantityButton(
                Icons.add,
                () {
                  setState(() => quantity++);
                  controller.increaseQuantity();
                  syncQuantityWithController();
                },
                false,
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total Amount',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '$currentCurrency ${(currentPrice * quantity).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.skyBlueBackgroundColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton(
      IconData icon, VoidCallback onPressed, bool isDisabled) {
    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: isDisabled
              ? Colors.grey.shade200
              : AppColors.skyBlueBackgroundColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDisabled
                ? Colors.grey.shade300
                : AppColors.skyBlueBackgroundColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Icon(
          icon,
          color: isDisabled
              ? Colors.grey.shade400
              : AppColors.skyBlueBackgroundColor,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return GetBuilder<BillingController>(
      id: controller.descriptionId,
      builder: (controller) {
        final product = controller.getProductByIdModel?.data;
        final description = product?.value?.description ??
            'No description available for this product.';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: AppTextStyle.mediumHeader.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
            10.height,
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(
                maxHeight: 200,
              ),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Text(
                  description,
                  style: AppTextStyle.mediumHeader.copyWith(
                    fontSize: 16,
                    color: AppColors.skyBlueBackgroundColor,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Total Price: ${currentCurrency} ${(currentPrice * quantity).toStringAsFixed(2)}',
              textAlign: TextAlign.center,
              style: AppTextStyle.mediumHeader.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.skyBlueBackgroundColor,
              ),
            ),
          ),
          12.height,
          Row(
            children: [
              Expanded(
                child: PrimaryElevatedButton(
                  label: 'Add to Cart',
                  onPressed: () async {
                    if (selectedVariantId != null) {
                      await controller.addToCartWithVariant(
                        productId: widget.productId,
                        quantity: quantity,
                      );
                    } else {
                      await controller.addToCartWithoutVariant(
                        productId: widget.productId,
                        quantity: quantity,
                      );
                    }
                  },
                ),
              ),
              16.width,
              Expanded(
                child: PrimaryElevatedButton(
                  label: 'Checkout',
                  onPressed: () {
                    controller.productQuantity = quantity;
                    controller.singleProductCheckout(
                      productId: widget.productId,
                      currency: currentCurrency,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
