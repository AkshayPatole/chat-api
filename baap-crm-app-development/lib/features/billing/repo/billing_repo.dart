import 'package:baap_crm_app/features/billing/model/get_product_byId_model.dart';
import 'package:baap_crm_app/features/billing/model/get_product_categories_model.dart';
import 'package:baap_crm_app/features/billing/model/get_product_model.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_all_cart_model.dart';

class BillingRepo {
  static final _instance = BillingRepo._internal();
  BillingRepo._internal();
  factory BillingRepo() {
    return _instance;
  }
  final NetworkService _service = getIt<NetworkService>();
  // getProducts api call
  Future<GetProductModel?> getProducts(
      {required String clientId,
      String? selectedCategoryId,
      String? productName}) async {
    try {
      Map<String, dynamic> payload = {};

      if (selectedCategoryId != null && selectedCategoryId.isNotEmpty) {
        payload["category_ids"] = [selectedCategoryId];
      }
      if (productName != null && productName.isNotEmpty) {
        payload["k"] = productName;
      }

      final response = await _service.postRequest(
        "${EndPoint.getProductUrl}/$clientId/get-products",
        body: payload,
      );
      return GetProductModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // cartCreate api call
  Future<Map<String, dynamic>?> cartCreate(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.cartCreate}/$clientId",
        body: payload,
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  // paymentLink api call
  Future<Map<String, dynamic>?> paymentLink(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.paymentLink}/$clientId/hdfc-payment-link",
        body: payload,
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  // getAllCart api call
  Future<GetAllCartResponseModel?> getAllCart(
      {required String clientId, required String userId}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.getAllCart}/$clientId/user/$userId",
        baseUrl: EndPoint.appBaseUrl,
      );
      return GetAllCartResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  // getProduct By id  api  call
  Future<GetProductByIdModel?> getProductsById(
      {required String clientId, required String productId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getProductById}/$clientId/product/$productId",
      );
      return GetProductByIdModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<GetProductCategoriesModel?> getProductCategory(
      {required String clientId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getProductCategoryUrl}/$clientId",
      );
      return GetProductCategoriesModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> orderCreate(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.orderCreate}/$clientId/order",
        body: payload,
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> deleteCart(
      {required String clientId, required String cartItemId}) async {
    try {
      final response = await _service.deleteRequest(
        "${EndPoint.cartDelete}/$clientId/cart-item/$cartItemId",
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }
    Future<Map<String, dynamic>?> orderHistory(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.orderHistory}/$clientId/orders/list",
        body: payload,
      );
      return response as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }
}
