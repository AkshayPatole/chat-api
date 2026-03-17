
class NotificationConfigurationResponse {
    int? statusCode;
    String? message;
    List<Channel>? channels;

    NotificationConfigurationResponse({
        this.statusCode,
        this.message,
        this.channels,
    });

    factory NotificationConfigurationResponse.fromJson(Map<String, dynamic> json) => NotificationConfigurationResponse(
        statusCode: json["status_code"],
        message: json["message"],
        channels: json["channels"] == null ? [] : List<Channel>.from(json["channels"]!.map((x) => Channel.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "message": message,
        "channels": channels == null ? [] : List<dynamic>.from(channels!.map((x) => x.toJson())),
    };
}

class Channel {
    bool? isActive;
    String? channelId;
    String? name;

    Channel({
        this.isActive,
        this.channelId,
        this.name,
    });

    factory Channel.fromJson(Map<String, dynamic> json) => Channel(
        isActive: json["is_active"],
        channelId: json["channel_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "is_active": isActive,
        "channel_id": channelId,
        "name": name,
    };
}
