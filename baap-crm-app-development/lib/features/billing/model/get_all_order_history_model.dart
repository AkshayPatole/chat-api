
class GetAllOrderHistoryModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? totalCount;
    int? currentPage;
    int? limit;
    int? totalPages;

    GetAllOrderHistoryModel({
        this.success,
        this.message,
        this.data,
        this.totalCount,
        this.currentPage,
        this.limit,
        this.totalPages,
    });

    factory GetAllOrderHistoryModel.fromJson(Map<String, dynamic> json) => GetAllOrderHistoryModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalCount: json["total_count"],
        currentPage: json["current_page"],
        limit: json["limit"],
        totalPages: json["total_pages"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total_count": totalCount,
        "current_page": currentPage,
        "limit": limit,
        "total_pages": totalPages,
    };
}

class Datum {
    String? orderId;
    String? userId;
    String? clientId;
    String? cartId;
    String? currency;
    String? invoiceNumber;
    String? orderDate;
    String? paymentMethod;
    String? paymentStatus;
    String? totalAmount;
    String? discountAmount;
    String? paidAmount;
    String? taxAmount;
    String? cgst;
    String? sgst;
    String? shippingFee;
    String? grandTotal;
    String? datumBillingAddress;
    String? datumShippingAddress;
    String? orderStatus;
    String? trackingNumber;
    String? deliveryDate;
    dynamic tripId;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    List<OrderItem>? orderItems;
    IngAddress? shippingAddress;
    IngAddress? billingAddress;

    Datum({
        this.orderId,
        this.userId,
        this.clientId,
        this.cartId,
        this.currency,
        this.invoiceNumber,
        this.orderDate,
        this.paymentMethod,
        this.paymentStatus,
        this.totalAmount,
        this.discountAmount,
        this.paidAmount,
        this.taxAmount,
        this.cgst,
        this.sgst,
        this.shippingFee,
        this.grandTotal,
        this.datumBillingAddress,
        this.datumShippingAddress,
        this.orderStatus,
        this.trackingNumber,
        this.deliveryDate,
        this.tripId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.orderItems,
        this.shippingAddress,
        this.billingAddress,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        orderId: json["order_id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        cartId: json["cart_id"],
        currency: json["currency"],
        invoiceNumber: json["invoice_number"],
        orderDate: json["order_date"],
        paymentMethod: json["payment_method"],
        paymentStatus: json["payment_status"],
        totalAmount: json["total_amount"],
        discountAmount: json["discount_amount"],
        paidAmount: json["paid_amount"],
        taxAmount: json["tax_amount"],
        cgst: json["cgst"],
        sgst: json["sgst"],
        shippingFee: json["shipping_fee"],
        grandTotal: json["grand_total"],
        datumBillingAddress: json["billing_address"],
        datumShippingAddress: json["shipping_address"],
        orderStatus: json["order_status"],
        trackingNumber: json["tracking_number"],
        deliveryDate: json["delivery_date"],
        tripId: json["trip_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        orderItems: json["order_items"] == null ? [] : List<OrderItem>.from(json["order_items"]!.map((x) => OrderItem.fromJson(x))),
        shippingAddress: json["Shipping_address"] == null ? null : IngAddress.fromJson(json["Shipping_address"]),
        billingAddress: json["Billing_address"] == null ? null : IngAddress.fromJson(json["Billing_address"]),
    );

    Map<String, dynamic> toJson() => {
        "order_id": orderId,
        "user_id": userId,
        "client_id": clientId,
        "cart_id": cartId,
        "currency": currency,
        "invoice_number": invoiceNumber,
        "order_date": orderDate,
        "payment_method": paymentMethod,
        "payment_status": paymentStatus,
        "total_amount": totalAmount,
        "discount_amount": discountAmount,
        "paid_amount": paidAmount,
        "tax_amount": taxAmount,
        "cgst": cgst,
        "sgst": sgst,
        "shipping_fee": shippingFee,
        "grand_total": grandTotal,
        "billing_address": datumBillingAddress,
        "shipping_address": datumShippingAddress,
        "order_status": orderStatus,
        "tracking_number": trackingNumber,
        "delivery_date": deliveryDate,
        "trip_id": tripId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "order_items": orderItems == null ? [] : List<dynamic>.from(orderItems!.map((x) => x.toJson())),
        "Shipping_address": shippingAddress?.toJson(),
        "Billing_address": billingAddress?.toJson(),
    };
}

class IngAddress {
    String? id;
    String? clientId;
    String? userId;
    String? type;
    int? houseNo;
    String? village;
    String? street;
    String? locality;
    String? city;
    String? state;
    String? country;
    String? zipCode;

    IngAddress({
        this.id,
        this.clientId,
        this.userId,
        this.type,
        this.houseNo,
        this.village,
        this.street,
        this.locality,
        this.city,
        this.state,
        this.country,
        this.zipCode,
    });

    factory IngAddress.fromJson(Map<String, dynamic> json) => IngAddress(
        id: json["id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        type: json["type"],
        houseNo: json["house_no"],
        village: json["village"],
        street: json["street"],
        locality: json["locality"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        zipCode: json["zip_code"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "user_id": userId,
        "type": type,
        "house_no": houseNo,
        "village": village,
        "street": street,
        "locality": locality,
        "city": city,
        "state": state,
        "country": country,
        "zip_code": zipCode,
    };
}

class OrderItem {
    String? itemId;
    String? orderId;
    String? productId;
    String? productVariantId;
    int? quantity;
    String? unitPrice;
    String? discount;
    String? tax;
    String? totalAmount;
    String? createdAt;
    String? updatedAt;
    Product? product;
    ProductVariant? productVariant;

    OrderItem({
        this.itemId,
        this.orderId,
        this.productId,
        this.productVariantId,
        this.quantity,
        this.unitPrice,
        this.discount,
        this.tax,
        this.totalAmount,
        this.createdAt,
        this.updatedAt,
        this.product,
        this.productVariant,
    });

    factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        itemId: json["item_id"],
        orderId: json["order_id"],
        productId: json["product_id"],
        productVariantId: json["product_variant_id"],
        quantity: json["quantity"],
        unitPrice: json["unit_price"],
        discount: json["discount"],
        tax: json["tax"],
        totalAmount: json["total_amount"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        product: json["product"] == null ? null : Product.fromJson(json["product"]),
        productVariant: json["product_variant"] == null ? null : ProductVariant.fromJson(json["product_variant"]),
    );

    Map<String, dynamic> toJson() => {
        "item_id": itemId,
        "order_id": orderId,
        "product_id": productId,
        "product_variant_id": productVariantId,
        "quantity": quantity,
        "unit_price": unitPrice,
        "discount": discount,
        "tax": tax,
        "total_amount": totalAmount,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "product": product?.toJson(),
        "product_variant": productVariant?.toJson(),
    };
}

class Product {
    String? productId;
    String? name;
    String? model;
    List<String>? characteristics;
    List<Media>? media;

    Product({
        this.productId,
        this.name,
        this.model,
        this.characteristics,
        this.media,
    });

    factory Product.fromJson(Map<String, dynamic> json) => Product(
        productId: json["product_id"],
        name: json["name"],
        model: json["model"],
        characteristics: json["characteristics"] == null ? [] : List<String>.from(json["characteristics"]!.map((x) => x)),
        media: json["media"] == null ? [] : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "product_id": productId,
        "name": name,
        "model": model,
        "characteristics": characteristics == null ? [] : List<dynamic>.from(characteristics!.map((x) => x)),
        "media": media == null ? [] : List<dynamic>.from(media!.map((x) => x.toJson())),
    };
}

class Media {
    String? id;
    String? productId;
    dynamic warehouseId;
    String? mediaOwnerType;
    String? mediaUrl;
    String? mediaType;
    dynamic caption;
    dynamic thumbnailUrl;
    dynamic durationSeconds;
    String? createdAt;
    String? updatedAt;

    Media({
        this.id,
        this.productId,
        this.warehouseId,
        this.mediaOwnerType,
        this.mediaUrl,
        this.mediaType,
        this.caption,
        this.thumbnailUrl,
        this.durationSeconds,
        this.createdAt,
        this.updatedAt,
    });

    factory Media.fromJson(Map<String, dynamic> json) => Media(
        id: json["id"],
        productId: json["product_id"],
        warehouseId: json["warehouse_id"],
        mediaOwnerType: json["media_owner_type"],
        mediaUrl: json["media_url"],
        mediaType: json["media_type"],
        caption: json["caption"],
        thumbnailUrl: json["thumbnail_url"],
        durationSeconds: json["duration_seconds"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "product_id": productId,
        "warehouse_id": warehouseId,
        "media_owner_type": mediaOwnerType,
        "media_url": mediaUrl,
        "media_type": mediaType,
        "caption": caption,
        "thumbnail_url": thumbnailUrl,
        "duration_seconds": durationSeconds,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}

class ProductVariant {
    String? productVariantId;
    String? currency;
    String? unitOfMeasure;
    String? size;
    int? marketPrice;
    int? regularPrice;
    int? buyingPrice;
    int? memberPrice;

    ProductVariant({
        this.productVariantId,
        this.currency,
        this.unitOfMeasure,
        this.size,
        this.marketPrice,
        this.regularPrice,
        this.buyingPrice,
        this.memberPrice,
    });

    factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        productVariantId: json["product_variant_id"],
        currency: json["currency"],
        unitOfMeasure: json["unit_of_measure"],
        size: json["size"],
        marketPrice: json["market_price"],
        regularPrice: json["regular_price"],
        buyingPrice: json["buying_price"],
        memberPrice: json["member_price"],
    );

    Map<String, dynamic> toJson() => {
        "product_variant_id": productVariantId,
        "currency": currency,
        "unit_of_measure": unitOfMeasure,
        "size": size,
        "market_price": marketPrice,
        "regular_price": regularPrice,
        "buying_price": buyingPrice,
        "member_price": memberPrice,
    };
}
