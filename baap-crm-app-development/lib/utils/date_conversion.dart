import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeConversion {
  DateTimeConversion._internal();
  static String _dateFormat = 'yyyy-MM-dd';

  static final DateTimeConversion _instance = DateTimeConversion._internal();

  factory DateTimeConversion() {
    return _instance;
  }

  /// Format 08:00 AM
  static String parseShiftTime(String inputDate) {
    try {
      DateTime parsedDate = DateTime.parse(inputDate);
      String formattedTime = DateFormat('hh:mm a').format(parsedDate);
      return formattedTime;
    } catch (e) {
      throw FormatException("Invalid DateTime format: $inputDate");
    }
  }

  ///Format 12th Jun
  static String parseShiftDay(String inputDateTime) {
    try {
      DateTime dateTime = DateTime.parse(inputDateTime);
      String formattedDate = DateFormat('d EEE').format(dateTime);
      return formattedDate;
    } on Exception {
      throw FormatException("Invalid DateTime format: $inputDateTime");
    }
  }

  static String formatShiftSelectedDate(DateTime inputDateTime) {
    try {
      final DateFormat formatter = DateFormat('EEE d, MMMM');
      return formatter.format(inputDateTime);
    } on Exception {
      throw FormatException("Invalid DateTime format: $inputDateTime");
    }
  }

// ***Most Imprtant formate  convert date and time
  static String formatShiftLogsDate(String isoDate) {
    try {
      DateTime parsedDate = DateTime.parse(isoDate);
      String formattedDate =
          DateFormat('dd/MM/yyyy, hh:mm a').format(parsedDate.toLocal());
      return formattedDate;
    } on Exception {
      throw FormatException("Invalid DateTime format: $isoDate");
    }
  }

  static String formatDateLead(dynamic dateTime) {
    try {
      final parsed =
          dateTime is DateTime ? dateTime : DateTime.parse(dateTime.toString());
      return DateFormat('dd-MM-yyyy').format(parsed);
    } catch (_) {
      return '';
    }
  }

  static String formatShiftRangeDateWithDetails(DateTime dateTime) {
    final DateTime utcDateTime = dateTime.toUtc();
    final String formattedDate = DateFormat('dd-MM-yyyy').format(utcDateTime);
    return formattedDate;
  }

  String formatTimestamp(int timestamp) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    String formattedTime = DateFormat('hh:mm a').format(dateTime);
    return formattedTime;
  }

  String updateStatusMapping(String shift) {
    String status;
    switch (shift) {
      case "available":
        status = "Available";
        break;
      case "less-preferred":
        status = "Less Preferred";
        break;
      case "not-available":
        status = "Not Available";
        break;
      default:
        status = '--- : ---';
    }
    return status;
  }

  static String formatFilteredDate(String isoDate) {
    try {
      DateTime parsedDate = DateTime.parse(isoDate);
      String formattedDate = DateFormat('d EEE').format(parsedDate);
      return formattedDate;
    } catch (e) {
      throw FormatException("Invalid DateTime format: $isoDate");
    }
  }

  static TimeOfDay parseTimeString(String timeStr) {
    try {
      final parsedTime = DateFormat('hh:mm a').parse(timeStr);
      return TimeOfDay(hour: parsedTime.hour, minute: parsedTime.minute);
    } catch (e) {
      return const TimeOfDay(hour: 9, minute: 0);
    }
  }

  static String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  static String formatDateFromTimestamp(dynamic timestamp) {
    if (timestamp == null) return "";

    int timeInMillis;

    if (timestamp is int) {
      timeInMillis = timestamp;
    } else if (timestamp is String) {
      try {
        timeInMillis = int.parse(timestamp);
      } catch (_) {
        return "";
      }
    } else {
      return "";
    }

    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeInMillis);
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
  }

  static String formatDate(String? dateTime) {
    if (dateTime == null) return '';
    try {
      final DateTime parsedDate = DateTime.parse(dateTime);
      return '${parsedDate.day.toString().padLeft(2, '0')}-'
          '${parsedDate.month.toString().padLeft(2, '0')}-'
          '${parsedDate.year}';
    } catch (e) {
      return dateTime;
    }
  }

  static String formatAPIDate(String? inputDate) {
    try {
      if (inputDate == null || inputDate.isEmpty) {
        return '';
      }

      DateTime localDate = DateFormat('dd/MM/yyyy').parse(inputDate);
      DateTime utcDate =
          DateTime.utc(localDate.year, localDate.month, localDate.day);
      return DateFormat("yyyy-MM-dd HH:mm:ss'+00:00'").format(utcDate);
    } catch (e) {
      return '';
    }
  }

  // Format: HH:mm
  static String formatTime(String? dateTime) {
    if (dateTime == null) return '';
    try {
      final DateTime parsedDate = DateTime.parse(dateTime).toLocal();
      return '${parsedDate.hour.toString().padLeft(2, '0')}:${parsedDate.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  static String formatOnlyUTCTime(String? inputDate) {
    if (inputDate == null || inputDate.isEmpty) return '';
    try {
      DateTime parsedDate = DateTime.parse(inputDate); // DON'T convert toLocal
      return DateFormat('hh:mm a').format(parsedDate); // e.g., 02:20 AM
    } catch (e) {
      return '';
    }
  }

  static String formatDateStringProfile(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '--';
    try {
      final date = DateTime.parse(dateStr).toLocal();
      return DateFormat(_dateFormat).format(date);
    } catch (e) {
      print('Error formatting profile date: $e');
      return '--';
    }
  }
}
