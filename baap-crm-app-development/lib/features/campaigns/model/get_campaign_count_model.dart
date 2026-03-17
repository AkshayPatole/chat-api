class GetAllCampaignCountModel {
    bool? success;
    String? message;
    int? totalCampaignCount;
    List<CampaignData>? data;

    GetAllCampaignCountModel({
        this.success,
        this.message,
        this.totalCampaignCount,
        this.data,
    });

    factory GetAllCampaignCountModel.fromJson(Map<String, dynamic> json) => GetAllCampaignCountModel(
        success: json["success"],
        message: json["message"],
        totalCampaignCount: json["total_campaign_count"],
        data: json["data"] == null ? [] : List<CampaignData>.from(json["data"]!.map((x) => CampaignData.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "total_campaign_count": totalCampaignCount,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class CampaignData {
    String? campaignType;
    int? count;

    CampaignData({
        this.campaignType,
        this.count,
    });

    factory CampaignData.fromJson(Map<String, dynamic> json) => CampaignData(
        campaignType: json["campaign_type"],
        count: json["count"],
    );

    Map<String, dynamic> toJson() => {
        "campaign_type": campaignType,
        "count": count,
    };
}
