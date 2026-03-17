class GetProductModel {
    bool? success;
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    GetProductModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory GetProductModel.fromJson(Map<String, dynamic> json) => GetProductModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Datum {
    String? productId;
    String? name;
    String? clientId;
    Value? value;
    String? model;
    List<String>? characteristics;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    List<ProductVariant>? productVariants;
    List<ProductCategory>? productCategory;
    List<ProductSubcategory>? productSubcategory;
    List<Media>? media;

    Datum({
        this.productId,
        this.name,
        this.clientId,
        this.value,
        this.model,
        this.characteristics,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.productVariants,
        this.productCategory,
        this.productSubcategory,
        this.media,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        productId: json["product_id"],
        name: json["name"],
        clientId: json["client_id"],
        value: json["value"] == null ? null : Value.fromJson(json["value"]),
        model: json["model"],
        characteristics: json["characteristics"] == null ? [] : List<String>.from(json["characteristics"]!.map((x) => x)),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        productVariants: json["product_variants"] == null ? [] : List<ProductVariant>.from(json["product_variants"]!.map((x) => ProductVariant.fromJson(x))),
        productCategory: json["product_category"] == null ? [] : List<ProductCategory>.from(json["product_category"]!.map((x) => ProductCategory.fromJson(x))),
        productSubcategory: json["product_subcategory"] == null ? [] : List<ProductSubcategory>.from(json["product_subcategory"]!.map((x) => ProductSubcategory.fromJson(x))),
        media: json["media"] == null ? [] : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "product_id": productId,
        "name": name,
        "client_id": clientId,
        "value": value?.toJson(),
        "model": model,
        "characteristics": characteristics == null ? [] : List<dynamic>.from(characteristics!.map((x) => x)),
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "product_variants": productVariants == null ? [] : List<dynamic>.from(productVariants!.map((x) => x.toJson())),
        "product_category": productCategory == null ? [] : List<dynamic>.from(productCategory!.map((x) => x.toJson())),
        "product_subcategory": productSubcategory == null ? [] : List<dynamic>.from(productSubcategory!.map((x) => x.toJson())),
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

class ProductCategory {
    String? id;

    ProductCategory({
        this.id,
    });

    factory ProductCategory.fromJson(Map<String, dynamic> json) => ProductCategory(
        id: json["id"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
    };
}

class ProductSubcategory {
    String? id;
    String? name;

    ProductSubcategory({
        this.id,
        this.name,
    });

    factory ProductSubcategory.fromJson(Map<String, dynamic> json) => ProductSubcategory(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class ProductVariant {
    String? productVariantId;
    String? productVariantName;
    String? color;
    String? size;
    String? variety;
    String? productDetails;
    int? buyingPrice;
    int? memberPrice;
    int? regularPrice;
    int? marketPrice;
    String? unitOfMeasure;
    String? currency;

    ProductVariant({
        this.productVariantId,
        this.productVariantName,
        this.color,
        this.size,
        this.variety,
        this.productDetails,
        this.buyingPrice,
        this.memberPrice,
        this.regularPrice,
        this.marketPrice,
        this.unitOfMeasure,
        this.currency,
    });

    factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        productVariantId: json["product_variant_id"],
        productVariantName: json["product_variant_name"],
        color: json["color"],
        size: json["size"],
        variety: json["variety"],
        productDetails: json["product_details"],
        buyingPrice: json["buying_price"],
        memberPrice: json["member_price"],
        regularPrice: json["regular_price"],
        marketPrice: json["market_price"],
        unitOfMeasure: json["unit_of_measure"],
        currency: json["currency"],
    );

    Map<String, dynamic> toJson() => {
        "product_variant_id": productVariantId,
        "product_variant_name": productVariantName,
        "color": color,
        "size": size,
        "variety": variety,
        "product_details": productDetails,
        "buying_price": buyingPrice,
        "member_price": memberPrice,
        "regular_price": regularPrice,
        "market_price": marketPrice,
        "unit_of_measure": unitOfMeasure,
        "currency": currency,
    };
}


class Value {
    String? description;
    String? termsAndConditions;

    Value({
        this.description,
        this.termsAndConditions,
    });

    factory Value.fromJson(Map<String, dynamic> json) => Value(
        description: json["description"],
        termsAndConditions: json["terms_and_conditions"],
    );

    Map<String, dynamic> toJson() => {
        "description": description,
        "terms_and_conditions": termsAndConditions,
    };
}

class Pagination {
    int? totalCount;
    int? page;
    int? limit;

    Pagination({
        this.totalCount,
        this.page,
        this.limit,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        totalCount: json["total_count"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "total_count": totalCount,
        "page": page,
        "limit": limit,
    };
}
