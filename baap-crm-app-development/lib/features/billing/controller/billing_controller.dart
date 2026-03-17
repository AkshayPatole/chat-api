import 'package:baap_crm_app/features/billing/model/get_product_categories_model.dart';
import 'package:baap_crm_app/features/billing/model/get_product_model.dart';
import 'package:baap_crm_app/features/billing/repo/billing_repo.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/navigation/route_manager.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_all_cart_model.dart';
import '../model/get_product_byId_model.dart';
import '../model/get_all_order_history_model.dart';
import '../widget/payment_bottom_sheet.dart';
import 'package:go_router/go_router.dart';

class BillingController extends GetxController {
  BillingRepo billingRepo = BillingRepo();

  TextEditingController productSearchController = TextEditingController();
  GetProductModel? getProductResponse;
  GetProductByIdModel? getProductByIdModel;

  bool productLoading = false;
  String productListKey = "product_list";
  String checkoutButtonKey = "checkout_button";
  String quantityKey = "quantity_key";
  String shoppingCardKey = "shopping_cart_key";
  String descriptionId = "description_id";
  String productDetailKey = "product_detail_key";
  bool showFilters = false;
  String selectedFilter = "All";
  TextEditingController customerNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  bool isCustomerNameValid = false;
  bool isPhoneNumberValid = false;
  String? customerNameError;
  String? phoneNumberError;
  String selectedPaymentMethod = 'UPI';
  String paymentFormKey = "payment_form_key";
  String? orderId;
  double? orderApiTotalAmount;
  final ValueNotifier<bool> showIconsNotifier = ValueNotifier(false);

  String filterKey = "filter_section";
  String headerKey = "header_section";

  // Product cart variables
  int productQuantity = 1;
  double buyingPrice = 0;
  double checkoutPrice = 0;

  // Cart and order variables
  String? currentCartId;
  bool isProcessingOrder = false;
  String? searchProductName;
  String? selectedCategoryId;

  @override
  void onClose() {
    customerNameController.dispose();
    phoneNumberController.dispose();
    productSearchController.dispose();
    showIconsNotifier.dispose();
    super.onClose();
  }

// getproduct list
  Future<void> getProducts({String? categoryId, String? productName}) async {
    productLoading = true;
    update([productListKey]);
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await billingRepo.getProducts(
        productName: productName,
        clientId: clientId,
        selectedCategoryId: categoryId,
      );
      if (response != null) {
        getProductResponse = response;
      }
    } catch (e) {
      //
    } finally {
      productLoading = false;
      update([productListKey]);
    }
  }

  void toggleFilters() {
    showFilters = !showFilters;
    if (selectedFilter != "All") {
      getProducts(productName: searchProductName);
    }
    selectedFilter = "All";
    update([filterKey]);
  }

  void applyFilter(String filterOption) {
    selectedFilter = filterOption;
    if (selectedFilter.toLowerCase() != "all") {
      selectedCategoryId = filterOptionNameAndId[selectedFilter];
      selectedCategoryId = selectedCategoryId;
      getProducts(
          categoryId: selectedCategoryId, productName: searchProductName);
    } else {
      selectedCategoryId = null;
      getProducts(productName: searchProductName);
    }
    update([filterKey]);
  }

  bool isFilterSelected(String option) {
    return selectedFilter == option;
  }

  void setupProduct({
    required double buyingPrices,
    required String productName,
    required String productId,
  }) {
    productQuantity = 1;
    buyingPrice = buyingPrices;
    checkoutPrice = buyingPrices;
    update([quantityKey, checkoutButtonKey]);
  }

  // Fixed cart creation method
  Future<Map<String, dynamic>?> cartCreates({
    required String productId,
    required int quantity,
    String? productVariantId,
  }) async {
    productLoading = true;
    update([checkoutButtonKey, shoppingCardKey]);
    try {
      showLoadingDialog();
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final payload = {
        "client_id": clientId,
        "user_id": userId,
        "cart_items": [
          {
            "product_id": productId,
            "quantity": quantity,
            if (productVariantId != null)
              "product_variant_id": productVariantId,
          }
        ]
      };

      final response = await billingRepo.cartCreate(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        String? extractedCartId;
        extractedCartId = response['cart_id']?.toString() ??
            response['cartId']?.toString() ??
            response['id']?.toString() ??
            response['data']?['cart_id']?.toString() ??
            response['data']?['cartId']?.toString() ??
            response['data']?['id']?.toString();

        if (extractedCartId != null && extractedCartId.isNotEmpty) {
          currentCartId = extractedCartId;
          ToastServices.success('Success', 'Cart created successfully');
          hideLoadingDialog();
          return response;
        }
      } else {
        ToastServices.error('Error', 'Failed to create cart');
        return null;
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to create cart: $e');
      return null;
    } finally {
      hideLoadingDialog();
      productLoading = false;
      update([checkoutButtonKey, shoppingCardKey]);
    }
    return null;
  }

  void onCartIconTap() async {
    // await getAllCarts();
    LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.cartlist);
  }

  void onBarcodeScannerTap() {}

  bool shouldShowMarketPrice(String marketPrice) {
    return marketPrice != "--" && marketPrice.isNotEmpty;
  }

  bool shouldShowDiscountBadge(double? discountPercentage) {
    return discountPercentage != null && discountPercentage > 0;
  }

  void increaseQuantity() {
    productQuantity++;
    updateCheckoutPrice();
    update([quantityKey, checkoutButtonKey, productDetailKey]);
  }

  void decreaseQuantity() {
    if (productQuantity <= 1) return;
    productQuantity--;
    updateCheckoutPrice();
    update([quantityKey, checkoutButtonKey, productDetailKey]);
  }

  // Fixed checkout method with proper flow
  Future<void> onCheckout({
    required String productId,
    String? currency,
  }) async {
    try {
      // Step 1: Create cart first
      final cartResponse = await cartCreates(
        productId: productId,
        quantity: productQuantity,
        productVariantId:
            selectedVariantId.isNotEmpty ? selectedVariantId : null,
      );

      if (cartResponse == null ||
          currentCartId == null ||
          currentCartId!.isEmpty) {
        ToastServices.error('Error', 'Failed to create cart or get cart ID');
        return;
      }
      update([cartIconKey]);

      // Step 2: Create order with the cart ID
      final orderResponse = await createOrder(
        productId: productId,
        quantity: productQuantity,
        productVariantId:
            selectedVariantId.isNotEmpty ? selectedVariantId : null,
        cartId: currentCartId,
      );

      if (orderResponse != null) {
        // Get total amount from order API response
        double orderTotalAmount = currentOrderTotalAmount;

        // Step 3: Show payment bottom sheet with order API total amount
        CommonBottomSheet.show(
          isDismissible: true,
          enableDrag: true,
          body: DraggableScrollableSheet(
            initialChildSize: 0.8,
            minChildSize: 0.6,
            maxChildSize: 0.8,
            expand: false,
            builder: (context, scrollController) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;
              return SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.only(bottom: bottomInset),
                  child: PaymentBottomSheet(
                    amount: orderTotalAmount,
                    currency: getProductByIdModel
                            ?.data?.variants?[selectedVariantIndex].currency ??
                        currency ??
                        'INR',
                    onPaymentLinkSend: (customerName, phoneNumber) {
                      generatePaymentLink(
                        customerName: customerName,
                        phoneNumber: phoneNumber,
                      );
                    },
                    onGenerateQRCode: () {
                      ToastServices.warning(
                        'Info',
                        'QR Code generation will be available soon',
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      } else {
        ToastServices.error('Error', 'Failed to create order');
      }
    } catch (e) {
      ToastServices.error('Error', 'Checkout failed: $e');
    }
  }

  // New method to create order
  Future<Map<String, dynamic>?> createOrder({
    required String productId,
    required int quantity,
    String? productVariantId,
    String? cartId,
  }) async {
    try {
      showLoadingDialog();
      isProcessingOrder = true;
      update([checkoutButtonKey]);

      // Validate that we have a cart ID
      if (cartId == null || cartId.isEmpty) {
        ToastServices.error('Error', 'Cart ID is required to create order');
        return null;
      }

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final payload = {
        "client_id": clientId,
        "user_id": userId,
        "cart_id": cartId,
        "order_date": DateTime.now().toUtc().toIso8601String(),
        "delivery_date": DateTime.now().toUtc().toIso8601String(),
      };

      final response = await billingRepo.orderCreate(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        final createdOrderId = response['order_id']?.toString() ??
            response['id']?.toString() ??
            response['data']?['order_id']?.toString() ??
            response['data']?['id']?.toString();
        orderId = createdOrderId;

        // Extract total amount from order API response
        orderApiTotalAmount = null; // Reset
        if (response['total_amount'] != null) {
          orderApiTotalAmount =
              double.tryParse(response['total_amount'].toString());
        } else if (response['grand_total'] != null) {
          orderApiTotalAmount =
              double.tryParse(response['grand_total'].toString());
        } else if (response['data'] != null && response['data'] is Map) {
          final data = response['data'] as Map<String, dynamic>;
          if (data['total_amount'] != null) {
            orderApiTotalAmount =
                double.tryParse(data['total_amount'].toString());
          } else if (data['grand_total'] != null) {
            orderApiTotalAmount =
                double.tryParse(data['grand_total'].toString());
          }
        }

        if (createdOrderId != null && createdOrderId.isNotEmpty) {
          ToastServices.success('Success', 'Order created successfully');
          await fetchOrderDetails(createdOrderId);
        } else {
          ToastServices.success('Success', 'Order created successfully');
        }

        hideLoadingDialog();
        getAllCarts();
        return response;
      } else {
        ToastServices.error('Error', 'Failed to create order');
        return null;
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to create order: $e');
      return null;
    } finally {
      hideLoadingDialog();
      isProcessingOrder = false;
      update([checkoutButtonKey]);
    }
  }

  // Method to fetch order details by order ID
  Future<void> fetchOrderDetails(String orderId) async {
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final payload = {
        "user_id": userId,
      };

      final response = await billingRepo.orderHistory(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        orderHistoryResponse = GetAllOrderHistoryModel.fromJson(response);
        update([orderHistoryListKey]);
      }
    } catch (e) {}
  }

  Future<void> generatePaymentLink({
    required String customerName,
    required String phoneNumber,
  }) async {
    try {
      if (orderId == null || orderId!.isEmpty) {
        ToastServices.error(
            'Error', 'Order ID is missing. Please create an order first.');
        return;
      }
      showLoadingDialog();
      update([checkoutButtonKey]);
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      // Get the total amount from the order API response
      double paymentAmount = currentOrderTotalAmount;

      // If we don't have the API amount, try to get it from order history
      if (paymentAmount == checkoutPrice &&
          orderHistoryResponse?.data != null) {
        final order = orderHistoryResponse!.data!.firstWhere(
          (order) => order.orderId == orderId,
          orElse: () => orderHistoryResponse!.data!.first,
        );

        if (order.totalAmount != null) {
          paymentAmount = double.tryParse(order.totalAmount!) ?? checkoutPrice;
        } else if (order.grandTotal != null) {
          paymentAmount = double.tryParse(order.grandTotal!) ?? checkoutPrice;
        }
      }

      final payload = {
        "amount": paymentAmount.toStringAsFixed(2),
        "customer_id": userId,
        "udf1": "I",
        "udf2": orderId,
        "udf3": clientId,
        "return_url":
            "https://development.d3kq8oy4csoq2n.amplifyapp.com/crm-configuration/credit?payment_success=true&t=1755325322574",
        "customer_name": customerName,
        "customer_phone": phoneNumber,
        "is_whatsapp": true
      };

      final response = await billingRepo.paymentLink(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        hideLoadingDialog();
        CommonBottomSheet.hideBottomSheet();
        ToastServices.success(
          'Success',
          'Payment link has been sent successfully',
        );
        getAllCarts();
      } else {
        hideLoadingDialog();
        ToastServices.error(
          'Error',
          'Failed to generate payment link',
        );
      }
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error(
        'Error',
        'An error occurred while generating payment link',
      );
    }
  }

  // Product variant variables
  String selectedVariantId = "";
  String selectedSize = "";
  String selectedColor = "";
  int selectedVariantIndex = 0;
  String productVariantKey = "product_variant_key";

  // Cart data
  GetAllCartResponseModel? cartResponse;
  bool isCartLoading = false;
  String cartListKey = "cart_list_key";
  String cartIconKey = "cart_icon_key";

  int get cartItemCount =>
      cartResponse?.data?.expand((cart) => cart.items ?? []).length ?? 0;

  Future<void> getAllCarts() async {
    try {
      isCartLoading = true;
      update([cartListKey, cartIconKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final response = await billingRepo.getAllCart(
        clientId: clientId,
        userId: userId,
      );

      if (response != null) {
        cartResponse = response;
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to fetch cart items');
    } finally {
      isCartLoading = false;
      update([cartListKey, cartIconKey]);
    }
  }

  // Order History
  GetAllOrderHistoryModel? orderHistoryResponse;
  bool isOrderHistoryLoading = false;
  String orderHistoryListKey = "order_history_list_key";

  Future<GetAllOrderHistoryModel?> orderHistory() async {
    try {
      isOrderHistoryLoading = true;
      update([orderHistoryListKey]);
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final payload = {
        "user_id": userId,
      };

      final response = await billingRepo.orderHistory(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        orderHistoryResponse = GetAllOrderHistoryModel.fromJson(response);
      }
      return orderHistoryResponse;
    } catch (e) {
      ToastServices.error('Error', 'Failed to load order history: $e');
      return null;
    } finally {
      isOrderHistoryLoading = false;
      update([orderHistoryListKey]);
    }
  }

  Future<void> getProductsById({required String productId}) async {
    productLoading = true;
    update(
        [productListKey, descriptionId, productDetailKey, productVariantKey]);

    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await billingRepo.getProductsById(
          clientId: clientId, productId: productId);
      if (response != null) {
        getProductByIdModel = response;
        if (response.data?.variants != null &&
            response.data!.variants!.isNotEmpty) {
          final firstVariant = response.data!.variants!.first;
          selectedVariantId = firstVariant.productVariantId ?? "";
          selectedSize = firstVariant.size ?? "";
          selectedColor = firstVariant.color ?? "";
          selectedVariantIndex = 0;
          buyingPrice = (firstVariant.buyingPrice ?? 0).toDouble();
          updateCheckoutPrice();
        } else {
          selectedVariantId = "";
          selectedSize = "";
          selectedColor = "";
          selectedVariantIndex = 0;
        }
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to fetch product details');
    } finally {
      productLoading = false;
      update([
        productListKey,
        descriptionId,
        productDetailKey,
        productVariantKey,
        quantityKey,
        checkoutButtonKey,
        cartIconKey
      ]);
    }
  }

  void selectVariant({
    required String variantId,
    required String size,
    required String color,
    required int index,
  }) {
    selectedVariantId = variantId;
    selectedSize = size;
    selectedColor = color;
    selectedVariantIndex = index;

    // Update price based on selected variant
    if (getProductByIdModel?.data?.variants != null &&
        index < getProductByIdModel!.data!.variants!.length) {
      final variant = getProductByIdModel!.data!.variants![index];
      buyingPrice = (variant.buyingPrice ?? 0).toDouble();
    }

    // Update checkout price
    updateCheckoutPrice();
    update([
      productVariantKey,
      quantityKey,
      checkoutButtonKey,
      productDetailKey,
    ]);
  }

  Future<void> addToCartWithVariant({
    required String productId,
    required int quantity,
  }) async {
    if (selectedVariantId.isEmpty) {
      ToastServices.warning('Warning', 'Please select a variant first');
      return;
    }

    final response = await cartCreates(
      productId: productId,
      quantity: quantity,
      productVariantId: selectedVariantId,
    );

    if (response != null) {
      update([cartIconKey]);
      await getAllCarts();
    }
  }

  Future<void> addToCartWithoutVariant({
    required String productId,
    required int quantity,
  }) async {
    final response = await cartCreates(
      productId: productId,
      quantity: quantity,
      productVariantId: selectedVariantId.isNotEmpty ? selectedVariantId : null,
    );

    if (response != null) {
      update([cartIconKey]);
      await getAllCarts();
    }
  }

  double getCurrentPriceForCheckout() {
    if (selectedVariantId.isNotEmpty &&
        getProductByIdModel?.data?.variants != null) {
      final variants = getProductByIdModel!.data!.variants!;
      final selectedVariant = variants.firstWhere(
        (v) => v.productVariantId == selectedVariantId,
        orElse: () => variants.first,
      );
      return (selectedVariant.buyingPrice ?? buyingPrice).toDouble();
    }
    return buyingPrice;
  }

  // Update checkout price based on current selection
  void updateCheckoutPrice() {
    checkoutPrice = getCurrentPriceForCheckout() * productQuantity;
    update([checkoutButtonKey, productDetailKey]);
  }

  Map<String, int> cartItemQuantities = {};
  String cartTotalKey = "cart_total_key";

  void initializeCartQuantities() {
    cartItemQuantities.clear();
    cartResponse?.data?.forEach((cart) {
      cart.items?.forEach((item) {
        if (item.cartItemId != null) {
          cartItemQuantities[item.cartItemId!] = item.quantity ?? 1;
        }
      });
    });
    update([cartListKey, cartTotalKey]);
  }

  double getTotalCartAmount() {
    final carts = cartResponse?.data ?? [];
    final int modelTotal =
        carts.fold(0, (sum, cart) => sum + (cart.totalPrice ?? 0));
    if (modelTotal > 0) return modelTotal.toDouble();

    double computedFallbackTotal = 0;
    for (final cart in carts) {
      for (final item in cart.items ?? []) {
        final int quantity =
            cartItemQuantities[item.cartItemId ?? ''] ?? item.quantity ?? 1;
        final double price =
            (item.product?.variant?.buyingPrice ?? 0).toDouble();
        computedFallbackTotal += price * quantity;
      }
    }
    return computedFallbackTotal;
  }

  Future<void> myCartCheckout({
    required String productId,
    String? currency,
  }) async {
    CommonBottomSheet.show(
      isDismissible: true,
      enableDrag: true,
      body: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.6,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          return SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.only(bottom: bottomInset),
              child: PaymentBottomSheet(
                amount: checkoutPrice,
                currency: getProductByIdModel
                        ?.data?.variants?[selectedVariantIndex].currency ??
                    currency ??
                    'INR',
                onPaymentLinkSend: (customerName, phoneNumber) {
                  generatePaymentLink(
                    customerName: customerName,
                    phoneNumber: phoneNumber,
                  );
                },
                onGenerateQRCode: () {
                  ToastServices.warning(
                    'Info',
                    'QR Code generation will be available soon',
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>?> deleteCart({
    required String clientId,
    required String cartItemId,
  }) async {
    try {
      isProcessingOrder = true;
      update();

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);

      final response = await billingRepo.deleteCart(
          clientId: clientId, cartItemId: cartItemId);

      if (response != null) {
        ToastServices.success('Success', 'cart deleted');
        getAllCarts();
        return response;
      } else {
        ToastServices.error('Error', 'Failed to delete cart');
        return null;
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to delete cart: $e');
      return null;
    } finally {
      isProcessingOrder = false;
      update([]);
    }
  }

  final List<String> filterOptions = [];
  final Map<String, dynamic> filterOptionNameAndId = {};

  GetProductCategoriesModel? productCategoriesResponse;
  Future<void> getProductCategories() async {
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await billingRepo.getProductCategory(
        clientId: clientId,
      );
      if (response != null) {
        productCategoriesResponse = response;
      }
      filterOptions.clear();
      filterOptionNameAndId.clear();
      productCategoriesResponse?.data?.forEach((category) {
        final name = category.categoryName?.capitalizeEachWord() ?? '';
        final id = category.id ?? '';

        if (name.isNotEmpty && id.isNotEmpty) {
          filterOptions.add(name);
          filterOptionNameAndId[name] = id;
        }
      });
      filterOptions.insert(0, "All");
    } catch (e) {
      LoggerService.log("An Error Occured");
    }
  }

// / Payment form validation methods
  void validateCustomerName() {
    final name = customerNameController.text.trim();
    if (name.isEmpty) {
      isCustomerNameValid = false;
      customerNameError = 'Customer name is required';
    } else if (name.length < 2) {
      isCustomerNameValid = false;
      customerNameError = 'Name must be at least 2 characters';
    } else if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
      isCustomerNameValid = false;
      customerNameError = 'Name can only contain letters and spaces';
    } else {
      isCustomerNameValid = true;
      customerNameError = null;
    }
    update([paymentFormKey]);
  }

  void validatePhoneNumber() {
    final phone = phoneNumberController.text.trim();
    if (phone.isEmpty) {
      isPhoneNumberValid = false;
      phoneNumberError = 'Phone number is required';
    } else if (phone.length != 10) {
      isPhoneNumberValid = false;
      phoneNumberError = 'Phone number must be 10 digits';
    } else if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone)) {
      isPhoneNumberValid = false;
      phoneNumberError = 'Enter a valid Indian mobile number';
    } else {
      isPhoneNumberValid = true;
      phoneNumberError = null;
    }
    update([paymentFormKey]);
  }

  bool get isPaymentFormValid => isCustomerNameValid && isPhoneNumberValid;

  void setPaymentMethod(String method) {
    selectedPaymentMethod = method;
    update([paymentFormKey]);
  }

  void onPaymentLinkSend() {
    if (isPaymentFormValid) {
      generatePaymentLink(
        customerName: customerNameController.text.trim(),
        phoneNumber: phoneNumberController.text.trim(),
      );
    }
  }

  void clearPaymentForm() {
    customerNameController.clear();
    phoneNumberController.clear();
    isCustomerNameValid = false;
    isPhoneNumberValid = false;
    customerNameError = null;
    phoneNumberError = null;
    selectedPaymentMethod = 'UPI';
    orderApiTotalAmount = null;
    update([paymentFormKey]);
  }

  double get currentOrderTotalAmount {
    return orderApiTotalAmount ?? checkoutPrice;
  }

  void setOrderApiTotalAmount(double amount) {
    orderApiTotalAmount = amount;
    update([paymentFormKey]);
  }

  void clearOrderApiTotalAmount() {
    orderApiTotalAmount = null;
    update([paymentFormKey]);
  }

  searchProduct(String value) async {
    // Update search state first
    if (value.isEmpty) {
      searchProductName = null;
    } else {
      searchProductName = value;
    }

    // Then perform search with current filter state
    await getProducts(
      productName: searchProductName,
      categoryId: selectedCategoryId,
    );
  }

  Future<void> refreshProducts() async {
    await getProducts(
      productName: searchProductName,
      categoryId: selectedCategoryId,
    );
  }

  void clearSearch() {
    productSearchController.clear();
  }

  //single product ordermethod method
  Future<Map<String, dynamic>?> singleCreateOrder({
    required String productId,
    required int quantity,
    String? productVariantId,
  }) async {
    try {
      showLoadingDialog();
      isProcessingOrder = true;
      update([checkoutButtonKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final payload = {
        "client_id": clientId,
        "user_id": userId,
        "order_date": DateTime.now().toUtc().toIso8601String(),
        "delivery_date": DateTime.now().toUtc().toIso8601String(),
        "order_items": [
          {
            "product_id": productId,
            "quantity": quantity,
            if (productVariantId != null)
              "product_variant_id": productVariantId,
          }
        ]
      };

      final response = await billingRepo.orderCreate(
        clientId: clientId,
        payload: payload,
      );

      if (response != null) {
        final createdOrderId = response['order_id']?.toString() ??
            response['id']?.toString() ??
            response['data']?['order_id']?.toString() ??
            response['data']?['id']?.toString();
        orderId = createdOrderId;

        // Extract total amount from order API response
        orderApiTotalAmount = null; // Reset
        if (response['total_amount'] != null) {
          orderApiTotalAmount =
              double.tryParse(response['total_amount'].toString());
        } else if (response['grand_total'] != null) {
          orderApiTotalAmount =
              double.tryParse(response['grand_total'].toString());
        } else if (response['data'] != null && response['data'] is Map) {
          final data = response['data'] as Map<String, dynamic>;
          if (data['total_amount'] != null) {
            orderApiTotalAmount =
                double.tryParse(data['total_amount'].toString());
          } else if (data['grand_total'] != null) {
            orderApiTotalAmount =
                double.tryParse(data['grand_total'].toString());
          }
        }

        if (createdOrderId != null && createdOrderId.isNotEmpty) {
          ToastServices.success('Success', 'Order created successfully');
          await fetchOrderDetails(createdOrderId);
        } else {
          ToastServices.success('Success', 'Order created successfully');
        }
        hideLoadingDialog();
        return response;
      } else {
        ToastServices.error('Error', 'Failed to create order');
        return null;
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to create order: $e');
      return null;
    } finally {
      hideLoadingDialog();
      isProcessingOrder = false;
      update([checkoutButtonKey]);
    }
  }

  ///single product checkout
  Future<void> singleProductCheckout({
    required String productId,
    String? currency,
  }) async {
    try {
      final orderResponse = await singleCreateOrder(
        productId: productId,
        quantity: productQuantity,
        productVariantId:
            selectedVariantId.isNotEmpty ? selectedVariantId : null,
      );

      if (orderResponse != null) {
        // Get total amount from order API response
        double orderTotalAmount = currentOrderTotalAmount;
        CommonBottomSheet.show(
          isDismissible: true,
          enableDrag: true,
          body: DraggableScrollableSheet(
            initialChildSize: 0.8,
            minChildSize: 0.6,
            maxChildSize: 0.8,
            expand: false,
            builder: (context, scrollController) {
              final bottomInset = MediaQuery.of(context).viewInsets.bottom;
              return SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.only(bottom: bottomInset),
                  child: PaymentBottomSheet(
                    amount: orderTotalAmount,
                    currency: getProductByIdModel
                            ?.data?.variants?[selectedVariantIndex].currency ??
                        currency ??
                        'INR',
                    onPaymentLinkSend: (customerName, phoneNumber) {
                      generatePaymentLink(
                        customerName: customerName,
                        phoneNumber: phoneNumber,
                      );
                    },
                    onGenerateQRCode: () {
                      ToastServices.warning(
                        'Info',
                        'QR Code generation will be available soon',
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      } else {
        ToastServices.error('Error', 'Failed to create order');
      }
    } catch (e) {
      ToastServices.error('Error', 'Checkout failed: $e');
    }
  }
}
