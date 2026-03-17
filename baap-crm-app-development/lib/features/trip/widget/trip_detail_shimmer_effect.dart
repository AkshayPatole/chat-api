import 'package:flutter/material.dart';

class TripDetailsShimmer extends StatefulWidget {
  const TripDetailsShimmer({super.key});

  @override
  State<TripDetailsShimmer> createState() => _TripDetailsShimmerState();
}

class _TripDetailsShimmerState extends State<TripDetailsShimmer>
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
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(6, (_) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Container(
              height: 16,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: _buildShimmerGradient(_animation.value),
              ),
            ),
          )),
        );
      },
    );
  }

  LinearGradient _buildShimmerGradient(double value) {
    return LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      stops: [
        value - 1,
        value,
        value + 1,
      ].map((stop) => stop.clamp(0.0, 1.0)).toList(),
      colors: const [
        Color(0xFFE0E0E0),
        Color(0xFFF5F5F5),
        Color(0xFFE0E0E0),
      ],
    );
  }
}
