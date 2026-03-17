import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';

class ShimmerCallCountWidget extends StatelessWidget {
  final String type;

  const ShimmerCallCountWidget({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Shimmer.fromColors(
        baseColor: AppColors.white.withOpacity(0.1),
        highlightColor: AppColors.white.withOpacity(0.3),
        child: Container(
          height: 80,
          width: 100,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 35,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              5.height,
              Container(
                width: 60,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
