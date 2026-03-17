import 'package:flutter/material.dart';

class ActionShimmerWidget extends StatefulWidget {
  final int itemCount;

  const ActionShimmerWidget({
    super.key,
    this.itemCount = 5,
  });

  @override
  State<ActionShimmerWidget> createState() => _ActionShimmerWidgetState();
}

class _ActionShimmerWidgetState extends State<ActionShimmerWidget>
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
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        return _buildShimmerItem();
      },
    );
  }

  Widget _buildShimmerItem() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon shimmer
              _buildShimmerBox(
                width: 40,
                height: 40,
                borderRadius: 20,
              ),

              const SizedBox(width: 16),

              // Content shimmer
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title shimmer
                    _buildShimmerBox(
                      width: double.infinity,
                      height: 18,
                      borderRadius: 4,
                    ),

                    const SizedBox(height: 8),

                    // Status shimmer
                    _buildShimmerBox(
                      width: 80,
                      height: 16,
                      borderRadius: 8,
                    ),

                    const SizedBox(height: 6),

                    // Description shimmer
                    _buildShimmerBox(
                      width: 120,
                      height: 14,
                      borderRadius: 4,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Arrow shimmer
              _buildShimmerBox(
                width: 20,
                height: 20,
                borderRadius: 4,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmerBox({
    required double width,
    required double height,
    required double borderRadius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.grey[300]!,
            Colors.grey[100]!,
            Colors.grey[300]!,
          ],
          stops: [
            (_animation.value - 1.0).clamp(0.0, 1.0),
            (_animation.value).clamp(0.0, 1.0),
            (_animation.value + 1.0).clamp(0.0, 1.0),
          ],
        ),
      ),
    );
  }
}
