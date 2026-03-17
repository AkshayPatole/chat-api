import 'dart:io';

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../constants/app_strings/local_storage_key_strings.dart';

typedef DateRangeCallback = void Function(DateTime startDate, DateTime endDate);

class ShowCalenderRageSheet {
  static void showCalenderRangeBottomSheet(
      {required DateRangeCallback onDateRangeSelected,
      required final DateTime? startDate,
      final DateTime? endDate}) {
    showModalBottomSheet(
        context: LocalStorageKeyStrings.appNavKey.currentContext!,
        isScrollControlled: true,
        builder: (context) => CustomDateRangeCalender(
              onDateRangeSelected: onDateRangeSelected,
              startDate: startDate,
              endDate: endDate,
            ));
  }
}

class CustomDateRangeCalender extends StatefulWidget {
  final DateRangeCallback onDateRangeSelected;
  final DateTime? startDate;
  final DateTime? endDate;
  const CustomDateRangeCalender(
      {super.key,
      required this.onDateRangeSelected,
      required this.endDate,
      required this.startDate});

  @override
  State<CustomDateRangeCalender> createState() =>
      _CustomDateRangeCalenderState();
}

class _CustomDateRangeCalenderState extends State<CustomDateRangeCalender> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.startDate;
    _endDate = widget.endDate;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Date Selection',
                    style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 18,
                        color: AppColors.backgroundColor,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.backgroundColor,
                  ))
            ],
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final day = DateTime(2023, 1, index + 1);
              final dayLabel = DateFormat.E().format(day).substring(0, 2);
              return Text(dayLabel,
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      color: AppColors.backgroundColor,
                      fontWeight: FontWeight.bold));
            }),
          ),
          16.height,
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(DateFormat('MMMM yyyy').format(_focusedDay),
                style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 18,
                    color: AppColors.skyBlueBackgroundColor,
                    fontWeight: FontWeight.bold)),
          ),
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: CalendarFormat.month,
            daysOfWeekVisible: false,
            rangeStartDay: _startDate,
            rangeEndDay: _endDate,
            // onDaySelected: (selectedDay, focusedDay) {
            //   setState(() {
            //     _startDate = selectedDay;
            //     _endDate = selectedDay;
            //   });
            // },
            onRangeSelected: (start, end, focusedDay) {
              setState(() {
                _startDate = start;
                _endDate = end;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            headerVisible: false,
            rangeSelectionMode: RangeSelectionMode.toggledOn,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: CalendarStyle(
              // Replace the current calendarStyle with this updated version:

              // Date text styles - set to white
              weekendTextStyle: TextStyle(color: Colors.black),
              outsideTextStyle: TextStyle(color: Colors.black),
              defaultTextStyle: TextStyle(color: Colors.black),

              // Range and selection styles
              rangeHighlightColor:
                  AppColors.skyBlueBackgroundColor.withOpacity(0.5),
              selectedDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.skyBlueBackgroundColor,
              ),
              markerDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.skyBlueBackgroundColor,
              ),
              todayDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                // borderRadius: BorderRadius.circular(10),
              ),
              rangeStartDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.skyBlueBackgroundColor,
                // borderRadius: BorderRadius.circular(10),
              ),
              rangeEndDecoration: BoxDecoration(
                shape: BoxShape.circle,
                // shape: BoxShape.rectangle,
                color: AppColors.skyBlueBackgroundColor,
                // borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          16.height,
          SafeArea(
            bottom: kIsWeb ? true : Platform.isAndroid,
            maintainBottomViewPadding: true,
            child: PrimaryElevatedButton(
              label: 'Confirm',
              buttonColor: AppColors.skyBlueBackgroundColor,
              onPressed: (_startDate != null && _endDate != null)
                  ? () {
                      if (_startDate != null && _endDate != null) {
                        widget.onDateRangeSelected(_startDate!, _endDate!);
                      }
                      Navigator.pop(context);
                    }
                  : null,
            ),
          ),
          20.height,
        ],
      ),
    );
  }
}
