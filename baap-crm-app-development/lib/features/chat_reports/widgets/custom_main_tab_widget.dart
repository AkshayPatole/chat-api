import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';

class CustomMainTabWidget extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final Function(int) onTabSelected;
  final Color backgroundColor;
  final bool showFilter;

  const CustomMainTabWidget({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.backgroundColor,
    this.showFilter = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  tabs.length,
                  (index) => GestureDetector(
                    onTap: () => onTabSelected(index),
                    child: Container(
                      margin: EdgeInsets.only(
                        right: index != tabs.length - 1 ? 12 : 0,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: selectedIndex == index
                            ? Colors.white.withOpacity(0.15)
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tabs[index],
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: selectedIndex == index
                              ? Colors.white
                              : AppColors.lightGrey,
                          fontWeight: selectedIndex == index
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: 16,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // if (showFilter)
          //   Container(
          //     margin: const EdgeInsets.only(left: 12),
          //     padding: const EdgeInsets.all(10),
          //     decoration: BoxDecoration(
          //       color: Colors.white.withOpacity(0.15),
          //       borderRadius: BorderRadius.circular(8),
          //     ),
          //     // child: const Icon(
          //     //   Icons.filter_alt_outlined,
          //     //   color: Colors.white,
          //     //   size: 18,
          //     // ),
          //   ),
        ],
      ),
    );
  }
}
