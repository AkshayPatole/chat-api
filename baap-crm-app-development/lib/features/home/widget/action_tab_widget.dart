import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/themes/app_text_style.dart';
import '../controller/action_contact_controller.dart';
import 'action_contact_widget.dart';

class ActionTabsWidget extends StatefulWidget {
  final ActionContactController actionContactController;

  const ActionTabsWidget({super.key, required this.actionContactController});

  @override
  State<ActionTabsWidget> createState() => _ActionTabsWidgetState();
}

class _ActionTabsWidgetState extends State<ActionTabsWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Helper method to get day value from index for display
  int _getDayValueFromIndex(int index) {
    switch (index) {
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 7;
      case 4:
        return 14;
      case 5:
        return 30;
      default:
        return 3; // Default to 3 days
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.actionContactController.getAllTodaysActions();
    });
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        switch (_tabController.index) {
          case 0:
            // Today Actions tab
            widget.actionContactController.getAllTodaysActions();
            break;
          case 1:
            // Inprogress Actions tab
            widget.actionContactController.getInprogressActions();
            break;
          case 2:
            // Pending Actions tab
            widget.actionContactController.getPendingActions();
            break;
          case 3:
            // Done Actions tab
            widget.actionContactController.getDoneActions();
            break;
        }
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    widget.actionContactController.clearAllFilters();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Tab Bar
              Flexible(
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppColors.skyBlueBackgroundColor,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.skyBlueBackgroundColor,
                  indicatorWeight: 3,
                  isScrollable: true,
                  labelStyle: AppTextStyle.largeNormalText.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                  unselectedLabelStyle: AppTextStyle.largeNormalText.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                  tabs: const [
                    Tab(text: "Today Actions"),
                    Tab(text: "Inprogress"),
                    Tab(text: "Pending"),
                    Tab(text: "Done"),
                  ],
                ),
              ),

              // Filter Icon (show for all tabs except Today Actions)
              if (_tabController.index != 0)
                GetBuilder<ActionContactController>(
                  id: widget.actionContactController.filterKey,
                  builder: (controller) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: InkWell(
                        onTap: () => _showFilterBottomSheet(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.skyBlueBackgroundColor
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.skyBlueBackgroundColor
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.filter_list,
                                color: AppColors.skyBlueBackgroundColor,
                                size: 18,
                              ),
                              4.width,
                              Text(
                                "${_getDayValueFromIndex(controller.selectedDateRange)}d",
                                style: AppTextStyle.smallHeader.copyWith(
                                  color: AppColors.skyBlueBackgroundColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Today Actions Tab
              ActionContactWidget(
                actionContactController: widget.actionContactController,
                actionType: ActionType.today,
              ),
              // Inprogress Actions Tab
              ActionContactWidget(
                actionContactController: widget.actionContactController,
                actionType: ActionType.inprogress,
              ),
              // Pending Actions Tab
              ActionContactWidget(
                actionContactController: widget.actionContactController,
                actionType: ActionType.pending,
              ),
              // Done Actions Tab
              ActionContactWidget(
                actionContactController: widget.actionContactController,
                actionType: ActionType.done,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return GetBuilder<ActionContactController>(
          id: widget.actionContactController.filterKey,
          builder: (controller) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  24.height,
                  // Title with Clear button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.filter_list,
                            color: AppColors.skyBlueBackgroundColor,
                            size: 24,
                          ),
                          12.width,
                          Text(
                            "Filter by Date Range",
                            style: AppTextStyle.largeNormalText.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.skyBlueBackgroundColor,
                            ),
                          ),
                        ],
                      ),
                      // Clear Button
                      InkWell(
                        onTap: () {
                          controller.clearAllFilters();
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Clear",
                                style: AppTextStyle.largeNormalText.copyWith(
                                  color: AppColors.skyBlueBackgroundColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  24.height,
                  ...([
                    {'days': 1, 'index': 1},
                    {'days': 3, 'index': 2},
                    {'days': 7, 'index': 3},
                    {'days': 14, 'index': 4},
                    {'days': 30, 'index': 5},
                  ].map((item) {
                    final days = item['days'] as int;
                    final index = item['index'] as int;
                    final isSelected = controller.selectedDateRange == index;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          controller.updateDateRangeFilter(
                              index); 
                          Navigator.of(context).pop();
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.skyBlueBackgroundColor
                                : Colors.grey.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.skyBlueBackgroundColor
                                  : Colors.grey.withOpacity(0.2),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        isSelected ? Colors.white : Colors.grey,
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        color: AppColors.skyBlueBackgroundColor,
                                        size: 16,
                                      )
                                    : null,
                              ),
                              16.width,
                              Text(
                                "$days Day${days > 1 ? 's' : ''}",
                                style: AppTextStyle.largeNormalText.copyWith(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              const Spacer(),
                              if (isSelected)
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                  size: 16,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList()),
                  SizedBox(height: MediaQuery.of(context).padding.bottom),
                ],
              ),
            );
          },
        );
      },
    );
  }
}