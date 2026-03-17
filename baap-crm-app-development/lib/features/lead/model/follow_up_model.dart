

import '../../../utils/constants/enum_constant.dart';

class FollowUpItem {
  final String title;
  final String date;
  final String time;
  final FollowUpType type;
  final String? content;

  FollowUpItem({
    required this.title,
    required this.date,
    required this.time,
    required this.type,
    this.content,
  });
}