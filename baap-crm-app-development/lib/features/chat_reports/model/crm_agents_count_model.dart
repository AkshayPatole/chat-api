class CrmAgentCountModel {
  ReportCounts? counts;

  CrmAgentCountModel({
    this.counts,
  });

  factory CrmAgentCountModel.fromJson(Map<String, dynamic> json) =>
      CrmAgentCountModel(
        counts: json["counts"] == null
            ? null
            : ReportCounts.fromJson(json["counts"]),
      );

  Map<String, dynamic> toJson() => {
        "counts": counts?.toJson(),
      };
}

class ReportCounts {
  int? a;
  int? i;

  ReportCounts({
    this.a,
    this.i,
  });

  factory ReportCounts.fromJson(Map<String, dynamic> json) => ReportCounts(
        a: json["A"],
        i: json["I"],
      );

  Map<String, dynamic> toJson() => {
        "A": a,
        "I": i,
      };
}
