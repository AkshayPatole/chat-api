

class GetRecentTripModel {
    String? message;
    List<RecentTrip>? trips;
    int? totalTrips;
    int? totalPages;
    int? currentPage;

    GetRecentTripModel({
        this.message,
        this.trips,
        this.totalTrips,
        this.totalPages,
        this.currentPage,
    });

    factory GetRecentTripModel.fromJson(Map<String, dynamic> json) => GetRecentTripModel(
        message: json["message"],
        trips: json["trips"] == null ? [] : List<RecentTrip>.from(json["trips"]!.map((x) => RecentTrip.fromJson(x))),
        totalTrips: json["total_trips"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "trips": trips == null ? [] : List<dynamic>.from(trips!.map((x) => x.toJson())),
        "total_trips": totalTrips,
        "total_pages": totalPages,
        "current_page": currentPage,
    };
}

class RecentTrip {
    String? tripId;
    String? tripStatus;
    String? startTime;
    dynamic endTime;
    String? clientId;
    String? userId;
    dynamic distanceCovered;
    String? tripNumber;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    User? user;
    dynamic duration;

    RecentTrip({
        this.tripId,
        this.tripStatus,
        this.startTime,
        this.endTime,
        this.clientId,
        this.userId,
        this.distanceCovered,
        this.tripNumber,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.duration,
    });

    factory RecentTrip.fromJson(Map<String, dynamic> json) => RecentTrip(
        tripId: json["trip_id"],
        tripStatus: json["trip_status"],
        startTime: json["start_time"],
        endTime: json["end_time"],
        clientId: json["client_id"],
        userId: json["user_id"],
        distanceCovered: json["distance_covered"],
        tripNumber: json["trip_number"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        duration: json["duration"],
    );

    Map<String, dynamic> toJson() => {
        "trip_id": tripId,
        "trip_status": tripStatus,
        "start_time": startTime,
        "end_time": endTime,
        "client_id": clientId,
        "user_id": userId,
        "distance_covered": distanceCovered,
        "trip_number": tripNumber,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "user": user?.toJson(),
        "duration": duration,
    };
}

class User {
    String? firstName;
    dynamic middleName;
    String? lastName;

    User({
        this.firstName,
        this.middleName,
        this.lastName,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
    };
}
