import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';

class LeadDetailShimmer extends StatefulWidget {
  const LeadDetailShimmer({super.key});

  @override
  State<LeadDetailShimmer> createState() => _LeadDetailShimmerState();
}

class _LeadDetailShimmerState extends State<LeadDetailShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header Section Shimmer
          _buildHeaderShimmer(),
          // Content Section Shimmer
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildTabsShimmer(),
                  20.height,
                  Expanded(child: _buildContentShimmer()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderShimmer() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.skyBlueBackgroundColor,
            AppColors.skyBlueBackgroundColor
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button and dropdown
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildShimmerBox(40, 40, borderRadius: 20),
                  _buildShimmerBox(100, 35, borderRadius: 20),
                ],
              ),
              20.height,
              // Name and phone
              _buildShimmerBox(200, 24, borderRadius: 4),
              8.height,
              _buildShimmerBox(120, 16, borderRadius: 4),
              20.height,
              // Action buttons
              Row(
                children: [
                  _buildShimmerBox(50, 50, borderRadius: 10),
                  15.width,
                  _buildShimmerBox(50, 50, borderRadius: 10),
                  15.width,
                  _buildShimmerBox(50, 50, borderRadius: 10),
                  const Spacer(),
                  _buildShimmerBox(50, 50, borderRadius: 25),
                ],
              ),
              20.height,
              // Info grid
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmerBox(60, 14, borderRadius: 4),
                        4.height,
                        _buildShimmerBox(40, 16, borderRadius: 4),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmerBox(70, 14, borderRadius: 4),
                        4.height,
                        _buildShimmerBox(50, 16, borderRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
              15.height,
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmerBox(50, 14, borderRadius: 4),
                        4.height,
                        _buildShimmerBox(30, 16, borderRadius: 4),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildShimmerBox(80, 14, borderRadius: 4),
                        4.height,
                        _buildShimmerBox(60, 16, borderRadius: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabsShimmer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        40.height,
        _buildShimmerBox(100, 20, borderRadius: 4),
        _buildShimmerBox(70, 20, borderRadius: 4),
        _buildShimmerBox(50, 20, borderRadius: 4),
        _buildShimmerBox(40, 20, borderRadius: 4),
      ],
    );
  }

  Widget _buildContentShimmer() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tags section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildShimmerBox(40, 16, borderRadius: 4),
              _buildShimmerBox(80, 16, borderRadius: 4),
            ],
          ),
          15.height,
          Row(
            children: [
              _buildShimmerBox(120, 35, borderRadius: 18),
              10.width,
              _buildShimmerBox(80, 35, borderRadius: 18),
            ],
          ),
          25.height,

          // Dropdowns
          _buildShimmerBox(100, 16, borderRadius: 4),
          10.height,
          _buildShimmerBox(double.infinity, 50, borderRadius: 8),
          20.height,

          _buildShimmerBox(110, 16, borderRadius: 4),
          10.height,
          _buildShimmerBox(double.infinity, 50, borderRadius: 8),
          30.height,

          // Personal Details
          _buildShimmerBox(130, 18, borderRadius: 4),
          20.height,

          // Name fields
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(70, 14, borderRadius: 4),
                    8.height,
                    _buildShimmerBox(80, 16, borderRadius: 4),
                  ],
                ),
              ),
              20.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(80, 14, borderRadius: 4),
                    8.height,
                    _buildShimmerBox(20, 16, borderRadius: 4),
                  ],
                ),
              ),
              20.height,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(70, 14, borderRadius: 4),
                    8.height,
                    _buildShimmerBox(70, 16, borderRadius: 4),
                  ],
                ),
              ),
            ],
          ),
          25.height,

          // Blood group and DOB
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(80, 14, borderRadius: 4),
                    8.height,
                    _buildShimmerBox(30, 16, borderRadius: 4),
                  ],
                ),
              ),
              40.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(80, 14, borderRadius: 4),
                    8.height,
                    Container(), // Empty for date
                  ],
                ),
              ),
            ],
          ),
          30.height,

          // Address section
          _buildShimmerBox(70, 18, borderRadius: 4),
          20.height,

          // Address fields
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(80, 14, borderRadius: 4),
                    8.height,
                    _buildShimmerBox(60, 16, borderRadius: 4),
                  ],
                ),
              ),
              20.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(60, 14, borderRadius: 4),
                    8.height,
                    Container(),
                  ],
                ),
              ),
              20.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShimmerBox(40, 14, borderRadius: 4),
                    8.height,
                    Container(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildShimmerBox(double width, double height,
      {double borderRadius = 0}) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (_animation.value - 1).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 1).clamp(0.0, 1.0),
              ],
              colors: const [
                Color(0xFFE0E0E0),
                Color(0xFFF5F5F5),
                Color(0xFFE0E0E0),
              ],
            ),
          ),
        );
      },
    );
  }
}