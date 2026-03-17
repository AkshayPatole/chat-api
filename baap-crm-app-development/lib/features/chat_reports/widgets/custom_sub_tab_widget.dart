import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';

class CustomSubTabWidget extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final Function(int) onTabSelected;
  final Color backgroundColor;
  final bool isLoading;

  const CustomSubTabWidget({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.backgroundColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: isLoading
          ? Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.skyBlueBackgroundColor,
                ),
              ),
            )
          : tabs.isEmpty
              ? Center(
                  child: Text(
                    'No data available',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(
                      tabs.length,
                      (index) => GestureDetector(
                        onTap: () => onTabSelected(index),
                        child: Container(
                          margin: EdgeInsets.only(
                            right: index != tabs.length - 1 ? 32 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: selectedIndex == index
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                          child: Text(
                            tabs[index],
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: selectedIndex == index
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.6),
                              fontWeight: selectedIndex == index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              fontSize: 14,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }
}