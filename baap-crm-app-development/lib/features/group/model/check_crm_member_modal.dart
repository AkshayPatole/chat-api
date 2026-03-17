
import 'dart:convert';

CheckCrmMember checkCrmMemberFromJson(String str) =>
    CheckCrmMember.fromJson(json.decode(str));

String checkCrmMemberToJson(CheckCrmMember data) => json.encode(data.toJson());

class CheckCrmMember {
  String? crmMemberId;

  CheckCrmMember({
    this.crmMemberId,
  });

  factory CheckCrmMember.fromJson(Map<String, dynamic> json) => CheckCrmMember(
        crmMemberId: json["crm_member_id"],
      );

  Map<String, dynamic> toJson() => {
        "crm_member_id": crmMemberId,
      };
}