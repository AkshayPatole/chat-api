import 'package:flutter/material.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

class CallListShimmer extends StatefulWidget {
  final int itemCount;

  const CallListShimmer({
    super.key,
    this.itemCount = 6,
  });

  @override
  State<CallListShimmer> createState() => _CallListShimmerState();
}

class _CallListShimmerState extends State<CallListShimmer>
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
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 0),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return ShimmerCallCard(
              animation: _animation,
            );
          },
        );
      },
    );
  }
}

class ShimmerCallCard extends StatelessWidget {
  final Animation<double> animation;

  const ShimmerCallCard({
    super.key,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.black12,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            // Profile Circle Shimmer
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: _buildShimmerGradient(),
              ),
            ),
            15.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name Shimmer
                  Container(
                    height: 18,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: _buildShimmerGradient(),
                    ),
                  ),
                  8.height,
                  Row(
                    children: [
                      // Phone Number Shimmer
                      Container(
                        height: 14,
                        width: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: _buildShimmerGradient(),
                        ),
                      ),
                      20.width,
                      Column(
                        children: [
                          // Call Type Icon Shimmer
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: _buildShimmerGradient(),
                            ),
                          ),
                          5.height,
                          // Time Shimmer
                          Container(
                            height: 10,
                            width: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: _buildShimmerGradient(),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Person Icon Shimmer
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: _buildShimmerGradient(),
                            ),
                          ),
                          15.width,
                          // Phone Icon Shimmer
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: _buildShimmerGradient(),
                            ),
                          ),
                          15.width,
                          // WhatsApp Icon Shimmer
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: _buildShimmerGradient(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _buildShimmerGradient() {
    return LinearGradient(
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
    );
  }
}
