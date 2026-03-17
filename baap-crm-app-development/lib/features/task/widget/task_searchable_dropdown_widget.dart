import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
              color: AppColors.backgroundColor,
            ),
            8.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.skyBlueBackgroundColor,
              ),
            ),
            10.width,
            Text(
              "Loading...",
              style: AppTextStyle.smallNormalText.copyWith(
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Searchable Dropdown Widget with Email/Mobile input support
class TaskEnhancedDropdownWidget extends StatefulWidget {
  final String hint;
  final List<String> items;
  final String? Function(String?)? validator;
  final Function(String?) onChanged;
  final String? selectedValue;
  final bool enableSearch;
  final Color? textColor;
  final Color? backgroundColor;
  final bool allowCustomInput; // New parameter to enable custom input
  final String? customInputHint; // Hint text for custom input

  const TaskEnhancedDropdownWidget({
    super.key,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.validator,
    this.selectedValue,
    this.enableSearch = true,
    this.textColor,
    this.backgroundColor,
    this.allowCustomInput = false, // Default false for backward compatibility
    this.customInputHint,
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
  bool _isCustomInput = false; // Track if user is entering custom input

  // Getter for text color with default fallback
  Color get textColor => widget.textColor ?? Colors.black87;

  // Getter for background color with default fallback
  Color get backgroundColor => widget.backgroundColor ?? Colors.white;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _selectedValue = widget.selectedValue;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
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

    // Simple mobile pattern (supports various formats)
    bool isMobile = RegExp(r'^[+]?[\d\s\-\(\)]{10,15}$')
        .hasMatch(input.replaceAll(' ', ''));

    return isEmail || isMobile;
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
      if (_isDropdownOpen) {
        _searchController.clear();
        _filteredItems = widget.items;
        _isCustomInput = false;
        Future.delayed(const Duration(milliseconds: 100), () {
          _searchFocusNode.requestFocus();
        });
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
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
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
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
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
                              ? textColor
                              : textColor.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.skyBlueBackgroundColor,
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
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search field
                  Padding(
                      padding: const EdgeInsets.all(12),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        cursorColor: AppColors.skyBlueBackgroundColor,
                        keyboardType: TextInputType.emailAddress,
                        inputFormatters: widget.allowCustomInput
                            ? [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9@a-zA-Z._+-]')),
                                LengthLimitingTextInputFormatter(
                                  _isNumeric(_searchController.text) ? 10 : 50,
                                ),
                              ]
                            : null,
                        decoration: InputDecoration(
                          hintText: widget.customInputHint ??
                              "Search or enter email/mobile...",
                          hintStyle: AppTextStyle.smallNormalText.copyWith(
                            color: textColor.withOpacity(0.6),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: textColor.withOpacity(0.6),
                            size: 18,
                          ),
                          filled: true,
                          fillColor: backgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.skyBlueBackgroundColor,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: textColor,
                          fontSize: 14,
                        ),
                        onChanged: (value) {
                          if (_isNumeric(value)) {
                            _searchController.value =
                                _searchController.value.copyWith(
                              text: value.length > 10
                                  ? value.substring(0, 10)
                                  : value,
                              selection: TextSelection.collapsed(
                                  offset: value.length.clamp(0, 10)),
                            );
                          } else {
                            if (value.length > 50) {
                              _searchController.value =
                                  _searchController.value.copyWith(
                                text: value.substring(0, 50),
                                selection: TextSelection.collapsed(offset: 50),
                              );
                            }
                          }
                        },
                      )),

                  // Custom input option (email/mobile)
                  if (widget.allowCustomInput &&
                      _isCustomInput &&
                      _searchController.text.trim().isNotEmpty)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _selectCustomInput,
                        child: Container(
                          height: 56,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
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
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Use: ${_searchController.text.trim()}",
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: textColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    2.height,
                                    Text(
                                      _searchController.text.contains('@')
                                          ? "Add as email"
                                          : "Add as mobile number",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: textColor.withOpacity(0.7),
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
                      padding: const EdgeInsets.only(
                          left: 16, right: 16, bottom: 16),
                      child: Center(
                        child: Column(
                          children: [
                            Text(
                              "No users found",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: textColor.withOpacity(0.6),
                              ),
                            ),
                            if (widget.allowCustomInput) ...[
                              4.height,
                              Text(
                                "Enter email or mobile number above",
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color: textColor.withOpacity(0.5),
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
                                    color: textColor,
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
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedValue,
        hint: Text(
          widget.hint,
          style: AppTextStyle.smallNormalText.copyWith(
            color: textColor.withOpacity(0.6),
          ),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.skyBlueBackgroundColor,
              width: 2,
            ),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        dropdownColor: backgroundColor,
        icon: Icon(
          Icons.keyboard_arrow_down,
          color: AppColors.skyBlueBackgroundColor,
        ),
        style: AppTextStyle.mediumNormalText.copyWith(
          color: textColor,
          fontSize: 14,
        ),
        items: widget.items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: textColor,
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

  bool _isNumeric(String input) {
    final numericRegex = RegExp(r'^[0-9]+$');
    return numericRegex.hasMatch(input);
  }
}
