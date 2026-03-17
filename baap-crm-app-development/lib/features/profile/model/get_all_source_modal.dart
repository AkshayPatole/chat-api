
import 'dart:convert';

GetAllSources getAllSourcesFromJson(String str) =>
    GetAllSources.fromJson(json.decode(str));

String getAllSourcesToJson(GetAllSources data) => json.encode(data.toJson());

class GetAllSources {
  String? message;
  List<Source>? sources;
  int? totalSources;

  GetAllSources({
    this.message,
    this.sources,
    this.totalSources,
  });

  factory GetAllSources.fromJson(Map<String, dynamic> json) => GetAllSources(
        message: json["message"],
        sources: json["sources"] == null
            ? []
            : List<Source>.from(
                json["sources"]!.map((x) => Source.fromJson(x))),
        totalSources: json["totalSources"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "sources": sources == null
            ? []
            : List<dynamic>.from(sources!.map((x) => x.toJson())),
        "totalSources": totalSources,
      };
}

class Source {
  String? sourceId;
  String? name;
  String? createdBy;
  String? updatedBy;
  String? createdOn;
  String? updatedOn;

  Source({
    this.sourceId,
    this.name,
    this.createdBy,
    this.updatedBy,
    this.createdOn,
    this.updatedOn,
  });

  factory Source.fromJson(Map<String, dynamic> json) => Source(
        sourceId: json["source_id"],
        name: json["name"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdOn: json["created_on"],
        updatedOn: json["updated_on"],
      );

  Map<String, dynamic> toJson() => {
        "source_id": sourceId,
        "name": name,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_on": createdOn,
        "updated_on": updatedOn,
      };
}