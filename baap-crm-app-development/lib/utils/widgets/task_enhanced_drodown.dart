import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

// Enhanced Section Widget (unchanged)
class TaskEnhancedDropdownSectionWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;

  const TaskEnhancedDropdownSectionWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.black,
            ),
            8.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        8.height,
        child,
      ],
    );
  }
}

// Loading Widget (unchanged)
class TaskLoadingDropdownWidget extends StatelessWidget {
  const TaskLoadingDropdownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.white.withOpacity(0.2),
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.white,
              ),
            ),
            10.width,
            Text(
              "Loading...",
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.textGreyColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Searchable Dropdown Widget with Custom Input Support
class TaskEnhancedDropdownWidget extends StatefulWidget {
  final String hint;
  final List<String> items;
  final String? Function(String?)? validator;
  final Function(String?) onChanged;
  final String? selectedValue;
  final bool enableSearch;
  final bool isSearchField; // New parameter to control search field visibility
  final bool allowCustomInput;
  final String? customInputHint;
  final Function(String)? onCustomInputSelected;

  const TaskEnhancedDropdownWidget({
    super.key,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.validator,
    this.selectedValue,
    this.enableSearch = true,
    this.isSearchField = true, // Default true to maintain backward compatibility
    this.allowCustomInput = false,
    this.customInputHint,
    this.onCustomInputSelected,
  });

  @override
  State<TaskEnhancedDropdownWidget> createState() =>
      _TaskEnhancedDropdownWidgetState();
}

class _TaskEnhancedDropdownWidgetState
    extends State<TaskEnhancedDropdownWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<String> _filteredItems = [];
  bool _isDropdownOpen = false;
  String? _selectedValue;
  bool _isCustomInput = false;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _selectedValue = widget.selectedValue;
    if (widget.isSearchField) {
      _searchController.addListener(_onSearchChanged);
    }
  }

  @override
  void dispose() {
    if (widget.isSearchField) {
      _searchController.removeListener(_onSearchChanged);
    }
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _filteredItems = widget.items
          .where((item) =>
              item.toLowerCase().contains(_searchController.text.toLowerCase()))
          .toList();

      // Check if this might be custom input (email or mobile)
      if (widget.allowCustomInput && _searchController.text.trim().isNotEmpty) {
        String searchText = _searchController.text.trim();
        _isCustomInput = _isEmailOrMobile(searchText) && _filteredItems.isEmpty;
      } else {
        _isCustomInput = false;
      }
    });
  }

  // Helper method to check if input looks like email or mobile number
  bool _isEmailOrMobile(String input) {
    // Simple email pattern
    bool isEmail = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(input);

    // Simple mobile pattern (supports various formats including international)
    bool isMobile =
        RegExp(r'^[+]?[\d\s\-\(\)]{10}$').hasMatch(input.replaceAll(' ', ''));

    return isEmail || isMobile;
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
      if (_isDropdownOpen) {
        if (widget.isSearchField) {
          _searchController.clear();
          _isCustomInput = false;
          Future.delayed(const Duration(milliseconds: 100), () {
            _searchFocusNode.requestFocus();
          });
        }
        _filteredItems = widget.items;
      }
    });
  }

  void _selectItem(String value) {
    setState(() {
      _selectedValue = value;
      _isDropdownOpen = false;
      _isCustomInput = false;
    });
    widget.onChanged(value);
  }

  void _selectCustomInput() {
    String customValue = _searchController.text.trim();
    if (customValue.isNotEmpty && _isEmailOrMobile(customValue)) {
      setState(() {
        _selectedValue = customValue;
        _isDropdownOpen = false;
        _isCustomInput = false;
      });

      // Notify parent about custom input selection
      if (widget.onCustomInputSelected != null) {
        widget.onCustomInputSelected!(customValue);
      }

      widget.onChanged(customValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enableSearch) {
      return _buildOriginalDropdown();
    }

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
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.black,
                  width: 0.5,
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
                          color: AppColors.black,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.black,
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
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    )
                  ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search field - only show if isSearchField is true
                  if (widget.isSearchField)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        cursorColor: AppColors.black,
                        decoration: InputDecoration(
                          hintText: widget.customInputHint ??
                              (widget.allowCustomInput
                                  ? "Search or enter email/mobile..."
                                  : "Search..."),
                          hintStyle: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.black.withOpacity(0.6),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.black.withOpacity(0.6),
                            size: 18,
                          ),
                          filled: true,
                          fillColor: AppColors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.black,
                              width: 0.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.black.withOpacity(0.2),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.black,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.black,
                          fontSize: 14,
                        ),
                      ),
                    ),

                  // Custom input option (email/mobile) - only show if allowCustomInput and isSearchField are true
                  if (widget.allowCustomInput &&
                      widget.isSearchField &&
                      _isCustomInput &&
                      _searchController.text.trim().isNotEmpty)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _selectCustomInput,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.skyBlueBackgroundColor
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.skyBlueBackgroundColor
                                  .withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _searchController.text.contains('@')
                                    ? Icons.email_outlined
                                    : Icons.phone_outlined,
                                color: AppColors.skyBlueBackgroundColor,
                                size: 18,
                              ),
                              12.width,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Use: ${_searchController.text.trim()}",
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: AppColors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    2.height,
                                    Text(
                                      _searchController.text.contains('@')
                                          ? "Schedule with email"
                                          : "Schedule with mobile number",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.black.withOpacity(0.7),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.add_circle_outline,
                                color: AppColors.skyBlueBackgroundColor,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Dropdown items
                  if (_filteredItems.isEmpty && !_isCustomInput)
                    Padding(
                      padding: EdgeInsets.only(
                          left: 16, right: 16, bottom: 16, top: widget.isSearchField ? 0 : 16),
                      child: Center(
                        child: Column(
                          children: [
                            Text(
                              "No team members found",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor.withOpacity(0.6),
                              ),
                            ),
                            if (widget.allowCustomInput && widget.isSearchField) ...[
                              4.height,
                              Text(
                                "Enter email or mobile number above to schedule",
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color:
                                      AppColors.textGreyColor.withOpacity(0.5),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  else if (_filteredItems.isNotEmpty)
                    LimitedBox(
                      maxHeight: _filteredItems.length * 48.0 > 200
                          ? 200
                          : _filteredItems.length * 48.0,
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: _filteredItems.length * 48.0 > 200
                            ? null
                            : const NeverScrollableScrollPhysics(),
                        itemCount: _filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = _filteredItems[index];

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => _selectItem(item),
                              child: Container(
                                height: 48,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.black,
                                    fontSize: 14,
                                  ),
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

  Widget _buildOriginalDropdown() {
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
      child: DropdownButtonFormField<String>(
        value: _selectedValue,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.textGreyColor.withOpacity(0.6),
          ),
          filled: true,
          fillColor: AppColors.cardBackgroundColor.withOpacity(0.8),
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
              color: AppColors.parentBgColor,
              width: 2,
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dropdownColor: AppColors.cardBackgroundColor,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          color: AppColors.parentBgColor,
        ),
        style: AppTextStyle.mediumNormalText.copyWith(
          color: AppColors.white,
          fontSize: 14,
        ),
        items: widget.items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          );
        }).toList(),
        onChanged: widget.onChanged,
        validator: widget.validator,
      ),
    );
  }
}