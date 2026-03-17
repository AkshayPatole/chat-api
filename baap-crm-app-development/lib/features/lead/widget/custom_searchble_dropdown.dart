// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomSearchableDropdown extends StatefulWidget {
  final List<String> items;
  final String selectedValue;
  final Function(String) onChanged;
  final Function(String)? onSearchChanged;

  const CustomSearchableDropdown({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    this.onSearchChanged,
  });

  @override
  State<CustomSearchableDropdown> createState() =>
      _CustomSearchableDropdownState();
}

class _CustomSearchableDropdownState extends State<CustomSearchableDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<bool> _isDropdownOpen = ValueNotifier(false);
  final ValueNotifier<List<String>> _filteredItems = ValueNotifier([]);
  String searchQuery = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _filteredItems.value = widget.items;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _isDropdownOpen.dispose();
    _filteredItems.dispose();
    super.dispose();
  }

  void _onSearchTextChanged(String query) {
    searchQuery = query;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.length >= 2) {
        widget.onSearchChanged?.call(query);
      } else if (query.isEmpty) {
        widget.onSearchChanged?.call('');
      }
    });

    _filteredItems.value = widget.items
        .where(
            (item) => item.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _isDropdownOpen.value = !_isDropdownOpen.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.selectedValue.isEmpty
                      ? "Select Member"
                      : widget.selectedValue,
                ),
                SvgPicture.asset(
                  AppImages.skyArrowDownWordIcon,
                  color: AppColors.lightGrey,
                ),
              ],
            ),
          ),
        ),
         Container(decoration: BoxDecoration( color: AppColors.white,),
           child: ValueListenableBuilder<bool>(
            valueListenable: _isDropdownOpen,
            builder: (_, isOpen, __) {
              if (!isOpen) return const SizedBox.shrink();
           
              return Column(
                children: [
                  Container(
                    decoration: BoxDecoration(),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchTextChanged,
                      decoration: InputDecoration(
                        hintText: "Search by name or number",
                        hintStyle: AppTextStyle.smallNormalText.copyWith(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                   
                      ),
                    ),
                  ),
                  ValueListenableBuilder<List<String>>(
                    valueListenable: _filteredItems,
                    builder: (_, items, __) => Container(
                      height: 160,
                      margin: const EdgeInsets.only(top: 0),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        // borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(2),
                        itemCount: items.length,
                        itemBuilder: (_, index) {
                          final item = items[index];
                          return InkWell(
                            onTap: () {
                              widget.onChanged(item);
                              _isDropdownOpen.value = false;
                              _searchController.clear();
                              searchQuery = "";
                              _filteredItems.value = widget.items;
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 4),
                              child: Text(
                                item,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
                   ),
         ),
      ],
    );
  }
}
