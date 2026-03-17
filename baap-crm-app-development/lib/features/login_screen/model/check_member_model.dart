class CheckMemberModel {
    bool? isActive;

    CheckMemberModel({
        this.isActive,
    });

    factory CheckMemberModel.fromJson(Map<String, dynamic> json) => CheckMemberModel(
        isActive: json["is_active"],
    );

    Map<String, dynamic> toJson() => {
        "is_active": isActive,
    };
}
