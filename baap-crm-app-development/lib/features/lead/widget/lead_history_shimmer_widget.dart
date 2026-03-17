import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/networks/network_service.dart';
import 'package:flutter/material.dart';

class LeadHistoryShimmer extends StatefulWidget {
  const LeadHistoryShimmer({super.key});

  @override
  State<LeadHistoryShimmer> createState() => _LeadHistoryShimmerState();
}

class _LeadHistoryShimmerState extends State<LeadHistoryShimmer>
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
      curve: Curves.easeInOutSine,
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
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.height,
          _buildShimmerContainer(
            width: 120,
            height: 20,
            borderRadius: 4,
            shimmerColors: [
              Colors.grey.shade300,
              Colors.grey.shade100,
              Colors.grey.shade300,
            ],
          ),
          const SizedBox(height: 20),
          
          // History cards shimmer
          ...List.generate(5, (index) => _buildHistoryCardShimmer(index)),
        ],
      ),
    );
  }

  Widget _buildHistoryCardShimmer(int index) {
    final shimmerThemes = [
      {
        'bg':Colors.grey.shade300,
        'border':Colors.grey.shade300,
        'shimmer': [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
      },
      {
        'bg':Colors.grey.shade300,
        'border': Colors.grey.shade300,
        'shimmer': [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
      },
      {
        'bg':Colors.grey.shade300,
        'border': Colors.grey.shade300,
        'shimmer': [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
      },
      {
        'bg':Colors.grey.shade300,
        'border':Colors.grey.shade300,
        'shimmer': [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
      },
      {
        'bg':Colors.grey.shade300,
        'border':Colors.grey.shade300,
        'shimmer': [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
      },
    ];

    final theme = shimmerThemes[index % shimmerThemes.length];
    final bgColor = theme['bg'] as Color;
    final borderColor = theme['border'] as Color;
    final shimmerColors = theme['shimmer'] as List<Color>;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor.withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Assignment flow shimmer
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor.withOpacity(0.1)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildUserBadgeShimmer(shimmerColors),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: _buildShimmerContainer(
                                width: 24,
                                height: 24,
                                borderRadius: 12,
                                shimmerColors: shimmerColors,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: _buildUserBadgeShimmer(shimmerColors),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Status badge shimmer
                      _buildShimmerContainer(
                        width: 100,
                        height: 28,
                        borderRadius: 20,
                        shimmerColors: shimmerColors,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBadgeShimmer(List<Color> shimmerColors) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          _buildShimmerContainer(
            width: 16,
            height: 16,
            borderRadius: 8,
            shimmerColors: shimmerColors,
          ),
          const SizedBox(height: 4),
          _buildShimmerContainer(
            width: 30,
            height: 10,
            borderRadius: 2,
            shimmerColors: shimmerColors,
          ),
          const SizedBox(height: 4),
          _buildShimmerContainer(
            width: 60,
            height: 12,
            borderRadius: 2,
            shimmerColors: shimmerColors,
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerContainer({
    required double width,
    required double height,
    required double borderRadius,
    required List<Color> shimmerColors,
  }) {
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
              colors: shimmerColors,
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
              transform: const GradientRotation(0),
            ),
          ),
        );
      },
    );
  }
}