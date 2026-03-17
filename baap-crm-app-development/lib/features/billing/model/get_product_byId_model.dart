// To parse this JSON data, do
//
//     final getProductByIdModel = getProductByIdModelFromJson(jsonString);

import 'dart:convert';

GetProductByIdModel getProductByIdModelFromJson(String str) => GetProductByIdModel.fromJson(json.decode(str));

String getProductByIdModelToJson(GetProductByIdModel data) => json.encode(data.toJson());

class GetProductByIdModel {
    bool? success;
    String? message;
    Data? data;

    GetProductByIdModel({
        this.success,
        this.message,
        this.data,
    });

    factory GetProductByIdModel.fromJson(Map<String, dynamic> json) => GetProductByIdModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    String? productId;
    String? name;
    String? clientId;
    Value? value;
    String? model;
    List<Tax>? taxes;
    List<dynamic>? characteristics;
    String? productCategoryId;
    String? productSubCategoryId;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    List<dynamic>? tagNames;
    List<Variant>? variants;
    List<Media>? media;

    Data({
        this.productId,
        this.name,
        this.clientId,
        this.value,
        this.model,
        this.taxes,
        this.characteristics,
        this.productCategoryId,
        this.productSubCategoryId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.tagNames,
        this.variants,
        this.media,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        productId: json["product_id"],
        name: json["name"],
        clientId: json["client_id"],
        value: json["value"] == null ? null : Value.fromJson(json["value"]),
        model: json["model"],
        taxes: json["taxes"] == null ? [] : List<Tax>.from(json["taxes"]!.map((x) => Tax.fromJson(x))),
        characteristics: json["characteristics"] == null ? [] : List<dynamic>.from(json["characteristics"]!.map((x) => x)),
        productCategoryId: json["product_category_id"],
        productSubCategoryId: json["product_sub_category_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        tagNames: json["tag_names"] == null ? [] : List<dynamic>.from(json["tag_names"]!.map((x) => x)),
        variants: json["variants"] == null ? [] : List<Variant>.from(json["variants"]!.map((x) => Variant.fromJson(x))),
        media: json["media"] == null ? [] : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "product_id": productId,
        "name": name,
        "client_id": clientId,
        "value": value?.toJson(),
        "model": model,
        "taxes": taxes == null ? [] : List<dynamic>.from(taxes!.map((x) => x.toJson())),
        "characteristics": characteristics == null ? [] : List<dynamic>.from(characteristics!.map((x) => x)),
        "product_category_id": productCategoryId,
        "product_sub_category_id": productSubCategoryId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "tag_names": tagNames == null ? [] : List<dynamic>.from(tagNames!.map((x) => x)),
        "variants": variants == null ? [] : List<dynamic>.from(variants!.map((x) => x.toJson())),
        "media": media == null ? [] : List<dynamic>.from(media!.map((x) => x.toJson())),
    };
}

class Media {
    String? id;
    String? productId;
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
        "media_url": mediaUrl,
        "media_type": mediaType,
        "caption": caption,
        "thumbnail_url": thumbnailUrl,
        "duration_seconds": durationSeconds,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}

class Tax {
    String? gst;
    String? cgst;

    Tax({
        this.gst,
        this.cgst,
    });

    factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        gst: json["GST"],
        cgst: json["CGST"],
    );

    Map<String, dynamic> toJson() => {
        "GST": gst,
        "CGST": cgst,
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

class Variant {
    String? productVariantId;
    String? productId;
    String? productVariantName;
    String? color;
    String? size;
    String? variety;
    String? productDetails;
    int? buyingPrice;
    int? memberPrice;
    int? regularPrice;
    int? marketPrice;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    String? unitOfMeasure;
    String? currency;

    Variant({
        this.productVariantId,
        this.productId,
        this.productVariantName,
        this.color,
        this.size,
        this.variety,
        this.productDetails,
        this.buyingPrice,
        this.memberPrice,
        this.regularPrice,
        this.marketPrice,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.unitOfMeasure,
        this.currency,
    });

    factory Variant.fromJson(Map<String, dynamic> json) => Variant(
        productVariantId: json["product_variant_id"],
        productId: json["product_id"],
        productVariantName: json["product_variant_name"],
        color: json["color"],
        size: json["size"],
        variety: json["variety"],
        productDetails: json["product_details"],
        buyingPrice: json["buying_price"],
        memberPrice: json["member_price"],
        regularPrice: json["regular_price"],
        marketPrice: json["market_price"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        unitOfMeasure: json["unit_of_measure"],
        currency: json["currency"],
    );

    Map<String, dynamic> toJson() => {
        "product_variant_id": productVariantId,
        "product_id": productId,
        "product_variant_name": productVariantName,
        "color": color,
        "size": size,
        "variety": variety,
        "product_details": productDetails,
        "buying_price": buyingPrice,
        "member_price": memberPrice,
        "regular_price": regularPrice,
        "market_price": marketPrice,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "unit_of_measure": unitOfMeasure,
        "currency": currency,
    };
}
