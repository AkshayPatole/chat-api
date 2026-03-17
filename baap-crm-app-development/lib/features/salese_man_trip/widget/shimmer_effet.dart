import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class TripShimmer extends StatelessWidget {
  const TripShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trip Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(height: 18, width: 80, color: Colors.white),
                Row(
                  children: [
                    Container(height: 14, width: 60, color: Colors.white),
                    16.width,
                    Container(height: 14, width: 60, color: Colors.white),
                  ],
                ),
              ],
            ),
            12.height,

            // Distance row
            Row(
              children: [
                Container(height: 16, width: 16, color: Colors.white),
                6.width,
                Container(height: 14, width: 100, color: Colors.white),
              ],
            ),
            12.height,

            // Status + Arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    6.width,
                    Container(height: 14, width: 100, color: Colors.white),
                  ],
                ),
                Container(height: 14, width: 16, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
