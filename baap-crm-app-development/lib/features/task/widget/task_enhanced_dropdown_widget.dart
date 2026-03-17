import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class TaskEnhancedDropdownWidgets extends StatefulWidget {
  final String hint;
  final List<String> items;
  final String? Function(String?)? validator;
  final Function(String?) onChanged;
  final String? selectedValue;
  final Function(String)? onSearchChanged;

  const TaskEnhancedDropdownWidgets({
    super.key,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.validator,
    this.selectedValue,
    this.onSearchChanged,
  });

  @override
  State<TaskEnhancedDropdownWidgets> createState() =>
      _TaskEnhancedDropdownWidgetsState();
}

class _TaskEnhancedDropdownWidgetsState
    extends State<TaskEnhancedDropdownWidgets> {
  bool _isDropdownOpen = false;
  String? _selectedValue;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<String> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.selectedValue;
    _filteredItems = List.from(widget.items);
  }

  @override
  void didUpdateWidget(TaskEnhancedDropdownWidgets oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update selected value when it changes from parent
    if (widget.selectedValue != oldWidget.selectedValue) {
      _selectedValue = widget.selectedValue;
    }
    // Update filtered items when items list changes
    if (widget.items != oldWidget.items) {
      _filteredItems = List.from(widget.items);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
      if (_isDropdownOpen) {
        _searchController.clear();
        _filteredItems = List.from(widget.items);
        // Trigger search with empty string to show all items
        if (widget.onSearchChanged != null) {
          widget.onSearchChanged!('');
        }
        // Focus on search field after dropdown opens
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            _searchFocusNode.requestFocus();
          }
        });
      }
    });
  }

  void _selectItem(String value) {
    setState(() {
      _selectedValue = value;
      _isDropdownOpen = false;
    });
    _searchController.clear();
    widget.onChanged(value);
  }

  void _onSearchChanged(String value) {
    setState(() {
      if (value.isEmpty) {
        _filteredItems = List.from(widget.items);
      } else {
        _filteredItems = widget.items
            .where((item) => item.toLowerCase().contains(value.toLowerCase()))
            .toList();
      }
    });

    // Also call the external search callback if provided
    if (widget.onSearchChanged != null) {
      widget.onSearchChanged!(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main dropdown button
          GestureDetector(
            onTap: _toggleDropdown,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isDropdownOpen
                      ? AppColors.backgroundColor
                      : AppColors.textGreyColor.withOpacity(0.2),
                  width: _isDropdownOpen ? 2 : 1,
                ),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectedValue ?? widget.hint,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: _selectedValue != null
                              ? AppColors.white
                              : AppColors.textGreyColor.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Icon(
                      _isDropdownOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.backgroundColor,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Dropdown menu
          if (_isDropdownOpen)
            Container(
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textGreyColor.withOpacity(0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search field
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      cursorColor: AppColors.backgroundColor,
                      decoration: InputDecoration(
                        hintText: "Search team members",
                        hintStyle: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.textGreyColor.withOpacity(0.6),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textGreyColor.withOpacity(0.6),
                          size: 18,
                        ),
                        filled: true,
                        fillColor:
                            AppColors.skyBlueBackgroundColor.withOpacity(0.8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.textGreyColor.withOpacity(0.2),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.textGreyColor.withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.backgroundColor,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),

                  // Dropdown items
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: _filteredItems.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                _searchController.text.isEmpty
                                    ? "No team members available"
                                    : "No team members found matching '${_searchController.text}'",
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color:
                                      AppColors.textGreyColor.withOpacity(0.6),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];
                              final isSelected = item == _selectedValue;

                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _selectItem(item),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.backgroundColor
                                              .withOpacity(0.1)
                                          : Colors.transparent,
                                    ),
                                    child: Row(
                                      children: [
                                        if (isSelected)
                                          const Icon(
                                            Icons.check,
                                            color: AppColors.backgroundColor,
                                            size: 16,
                                          ),
                                        if (isSelected)
                                          const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item,
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              color: AppColors.white,
                                              fontSize: 14,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
