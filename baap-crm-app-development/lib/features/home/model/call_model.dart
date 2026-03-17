import 'dart:ui';

import '../../../utils/constants/enum_constant.dart';

class CallItem {
   String name;
  final String phoneNumber;
  final CallType callType;
  final String initial;
  final Color initialBgColor;
  final DateTime timestamp;
  bool isLead;
  String? leadId;

  CallItem({
    required this.name,
    required this.phoneNumber,
    required this.callType,
    required this.initial,
    required this.initialBgColor,
    required this.timestamp,
    this.isLead = false,
    this.leadId,
  });
}
