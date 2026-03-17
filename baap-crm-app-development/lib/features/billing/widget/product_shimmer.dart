import 'package:flutter/material.dart';

class ProductShimmer extends StatefulWidget {
  final int itemCount;

  const ProductShimmer({
    super.key,
    this.itemCount = 8,
  });

  @override
  State<ProductShimmer> createState() => _ProductShimmerState();
}

class _ProductShimmerState extends State<ProductShimmer>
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
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return ShimmerCartCard(
              animation: _animation,
            );
          },
        );
      },
    );
  }
}

class ShimmerCartCard extends StatelessWidget {
  final Animation<double> animation;

  const ShimmerCartCard({
    super.key,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Product image placeholder with purple background like your image
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFE8E3FF), // Light purple background
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: _buildShimmerContainer(
                width: 24,
                height: 24,
                borderRadius: 4,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name (longer shimmer like "headphone 2")
                _buildShimmerContainer(
                  width: double.infinity * 0.7,
                  height: 16,
                  borderRadius: 4,
                ),
                const SizedBox(height: 6),
                // Price (shorter shimmer like "500")
                _buildShimmerContainer(
                  width: 50,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 4),
                // Quantity text (very short shimmer)
                _buildShimmerContainer(
                  width: 70,
                  height: 12,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerContainer({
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
          stops: [
            animation.value - 1,
            animation.value,
            animation.value + 1,
          ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
          colors: const [
            Color(0xFFE0E0E0),
            Color(0xFFF5F5F5),
            Color(0xFFE0E0E0),
          ],
        ),
      ),
    );
  }
} 