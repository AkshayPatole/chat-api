class GetAllCartResponseModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? page;
    int? limit;
    int? totalCount;

    GetAllCartResponseModel({
        this.success,
        this.message,
        this.data,
        this.page,
        this.limit,
        this.totalCount,
    });

    factory GetAllCartResponseModel.fromJson(Map<String, dynamic> json) => GetAllCartResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalCount: json["total_count"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "total_count": totalCount,
    };
}

class Datum {
    String? cartId;
    String? clientId;
    String? userId;
    String? createdAt;
    List<Item>? items;
    int? totalPrice;

    Datum({
        this.cartId,
        this.clientId,
        this.userId,
        this.createdAt,
        this.items,
        this.totalPrice,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        cartId: json["cart_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        createdAt: json["created_at"],
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        totalPrice: json["total_price"],
    );

    Map<String, dynamic> toJson() => {
        "cart_id": cartId,
        "client_id": clientId,
        "user_id": userId,
        "created_at": createdAt,
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
        "total_price": totalPrice,
    };
}

class Item {
    String? cartItemId;
    int? quantity;
    Product? product;

    Item({
        this.cartItemId,
        this.quantity,
        this.product,
    });

    factory Item.fromJson(Map<String, dynamic> json) => Item(
        cartItemId: json["cart_item_id"],
        quantity: json["quantity"],
        product: json["product"] == null ? null : Product.fromJson(json["product"]),
    );

    Map<String, dynamic> toJson() => {
        "cart_item_id": cartItemId,
        "quantity": quantity,
        "product": product?.toJson(),
    };
}

class Product {
    String? productId;
    String? productName;
    Variant? variant;
    List<Image>? images;

    Product({
        this.productId,
        this.productName,
        this.variant,
        this.images,
    });

    factory Product.fromJson(Map<String, dynamic> json) => Product(
        productId: json["product_id"],
        productName: json["product_name"],
        variant: json["variant"] == null ? null : Variant.fromJson(json["variant"]),
        images: json["images"] == null ? [] : List<Image>.from(json["images"]!.map((x) => Image.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "product_id": productId,
        "product_name": productName,
        "variant": variant?.toJson(),
        "images": images == null ? [] : List<dynamic>.from(images!.map((x) => x.toJson())),
    };
}

class Image {
    String? mediaId;
    String? mediaUrl;

    Image({
        this.mediaId,
        this.mediaUrl,
    });

    factory Image.fromJson(Map<String, dynamic> json) => Image(
        mediaId: json["media_id"],
        mediaUrl: json["media_url"],
    );

    Map<String, dynamic> toJson() => {
        "media_id": mediaId,
        "media_url": mediaUrl,
    };
}

class Variant {
    String? variantId;
    int? memberPrice;
    int? buyingPrice;
    int? regularPrice;
    String? currency;
    String? unitOfMeasure;
    String? productVariantName;
    String? color;

    Variant({
        this.variantId,
        this.memberPrice,
        this.buyingPrice,
        this.regularPrice,
        this.currency,
        this.unitOfMeasure,
        this.productVariantName,
        this.color,
    });

    factory Variant.fromJson(Map<String, dynamic> json) => Variant(
        variantId: json["variant_id"],
        memberPrice: json["member_price"],
        buyingPrice: json["buying_price"],
        regularPrice: json["regular_price"],
        currency: json["currency"],
        unitOfMeasure: json["unit_of_measure"],
        productVariantName: json["product_variant_name"],
        color: json["color"],
    );

    Map<String, dynamic> toJson() => {
        "variant_id": variantId,
        "member_price": memberPrice,
        "buying_price": buyingPrice,
        "regular_price": regularPrice,
        "currency": currency,
        "unit_of_measure": unitOfMeasure,
        "product_variant_name": productVariantName,
        "color": color,
    };
}
