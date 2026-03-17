
class GetUserByClientModel {
    String? message;
    List<Datum>? data;
    int? totalCount;
    int? totalPages;
    int? currentPage;

    GetUserByClientModel({
        this.message,
        this.data,
        this.totalCount,
        this.totalPages,
        this.currentPage,
    });

    factory GetUserByClientModel.fromJson(Map<String, dynamic> json) => GetUserByClientModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalCount: json["total_count"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
    };
}

class Datum {
    String? id;
    Title? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    Status? status;
    String? gender;

    Datum({
        this.id,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.status,
        this.gender,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        title: titleValues.map[json["title"]]!,
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: statusValues.map[json["status"]]!,
        gender: json["gender"],
);

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": titleValues.reverse[title],
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": statusValues.reverse[status],
        "gender": gender,
    };
}



enum Status {
    ACTIVE
}

final statusValues = EnumValues({
    "active": Status.ACTIVE
});

enum Title {
    MISS,
    MR
}

final titleValues = EnumValues({
    "Miss": Title.MISS,
    "Mr": Title.MR
});


class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
