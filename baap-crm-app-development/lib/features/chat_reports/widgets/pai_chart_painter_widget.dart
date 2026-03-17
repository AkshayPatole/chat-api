import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../../utils/constants/app_colors.dart';
import '../model/crm_agents_count_model.dart';
import '../model/crm_leads_count_model.dart';

class PieChartPainter extends CustomPainter {
  final int selectedTab;
  final CrmLeadsCountModel? countsData;
  final ReportCounts? agentData;

  PieChartPainter(this.selectedTab, this.countsData, this.agentData);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5;
    final innerRadius = radius * 0.5; // For donut effect

    // Get actual data based on selected tab and counts
    final data = _getChartData();

    // If no data or all zeros, show empty state
    if (data.isEmpty || data.every((item) => item.percentage == 0)) {
      _drawEmptyState(canvas, center, radius, innerRadius);
      return;
    }

    double startAngle = -90 * (math.pi / 180);

    // Draw shadow for depth
    _drawShadow(canvas, center, radius + 5);

    // Draw segments
    for (int i = 0; i < data.length; i++) {
      final pieData = data[i];
      if (pieData.percentage > 0) {
        // Only draw segments with actual data
        final sweepAngle = pieData.percentage * 2 * math.pi;

        // Create gradient paint
        final paint = Paint()
          ..shader = RadialGradient(
            colors: [
              pieData.color.withOpacity(0.8),
              pieData.color,
              pieData.color.withOpacity(0.9),
            ],
            stops: const [0.0, 0.7, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.fill;

        // Draw main segment
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          sweepAngle,
          true,
          paint,
        );

        // Draw highlight on segment
        _drawSegmentHighlight(
            canvas, center, radius, startAngle, sweepAngle, pieData.color);

        // Draw separator lines
        if (i < data.length - 1) {
          _drawSeparatorLine(canvas, center, radius, startAngle + sweepAngle);
        }

        startAngle += sweepAngle;
      }
    }

    // Draw inner circle for donut effect
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, innerRadius, innerPaint);

    // Draw inner shadow
    final innerShadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, innerRadius, innerShadowPaint);

    // Draw center content
    _drawCenterContent(canvas, center, innerRadius, data);

    // Draw outer ring
    final outerRingPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius, outerRingPaint);
  }

  List<PieData> _getChartData() {
    if (selectedTab == 0 && countsData != null) {
      // Dynamic leads data
      final dataList = countsData!.data ?? [];

      if (dataList.isEmpty) return [];
      // Calculate total for percentage calculation
      final total = dataList.fold(0, (sum, datum) => sum + (datum.count ?? 0));

      if (total == 0) return [];
      List<PieData> chartData = [];

      for (int i = 0; i < dataList.length; i++) {
        final datum = dataList[i];
        if (datum.count != null && datum.count! > 0) {
          final percentage = datum.count! / total;
          final color = _getColorForStatus(datum.status ?? '', i);
          final label = _capitalizeFirst(datum.status ?? '');

          chartData.add(PieData(color, percentage, label, datum.count!));
        }
      }

      return chartData;
    } else if (selectedTab == 1) {
      final active = agentData?.a ?? 0;
      final inactive = agentData?.i ?? 0;
      final total = active + inactive;

      // Fix: Check if total is 0 to avoid division by zero
      if (total == 0) return [];

      return [
        PieData(const Color(0xFF10B981), active / total, 'Active', active),
        PieData(
            const Color(0xFFEF4444), inactive / total, 'Inactive', inactive),
      ];
    } else if (selectedTab == 2) {
      // Revenue data - using hardcoded for now
      return [
        PieData(const Color(0xFF3B82F6), 0.60, 'Monthly', 300),
        PieData(const Color(0xFF06B6D4), 0.25, 'Quarterly', 125),
        PieData(const Color(0xFF84CC16), 0.15, 'Yearly', 75),
      ];
    }

    return [];
  }

  Color _parseColor(String? colorString, Color fallback) {
    if (colorString == null || colorString.isEmpty) return fallback;
    String hex = colorString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex'; // add alpha if missing
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  /// Get color for status dynamically
  Color _getColorForStatus(String status, int index) {
    // If status is a hex color, use it
    final colorFromHex = _parseColor(status, Colors.transparent);
    if (colorFromHex != Colors.transparent) {
      return colorFromHex.withOpacity(0.85);
    }

    // Predefined palette of visually distinct colors
    const palette = [
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
      Color(0xFF06B6D4),
      Color(0xFFEC4899),
      Color(0xFF84CC16),
      Color(0xFF6366F1),
      Color(0xFFFB7185),
      Color(0xFF1F2937),
      Color(0xFF6B7280),
    ];

    if (index < palette.length) {
      return palette[index].withOpacity(0.85);
    }
    final hue = (index * 360 / 100) % 360;
    final color = HSLColor.fromAHSL(
      0.85,
      hue,
      0.65,
      0.55,
    ).toColor();

    return color;
  }

  /// Helper function to capitalize first letter
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  void _drawEmptyState(
      Canvas canvas, Offset center, double radius, double innerRadius) {
    // Draw empty circle
    final emptyPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, emptyPaint);

    // Draw inner circle
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, innerRadius, innerPaint);

    // Draw "No Data" text
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'No Data',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 16,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    final textOffset = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2,
    );

    textPainter.paint(canvas, textOffset);
  }

  void _drawShadow(Canvas canvas, Offset center, double radius) {
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(center + const Offset(3, 3), radius, shadowPaint);
  }

  void _drawSegmentHighlight(Canvas canvas, Offset center, double radius,
      double startAngle, double sweepAngle, Color color) {
    final highlightPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final highlightRadius = radius * 0.95;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: highlightRadius),
      startAngle + sweepAngle * 0.1,
      sweepAngle * 0.8,
      false,
      highlightPaint,
    );
  }

  void _drawSeparatorLine(
      Canvas canvas, Offset center, double radius, double angle) {
    final separatorPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final innerRadius = radius * 0.5;
    final startPoint = Offset(
      center.dx + innerRadius * math.cos(angle),
      center.dy + innerRadius * math.sin(angle),
    );
    final endPoint = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );

    canvas.drawLine(startPoint, endPoint, separatorPaint);
  }

  void _drawCenterContent(
      Canvas canvas, Offset center, double innerRadius, List<PieData> data) {
    // Calculate total count for center display
    final totalCount = data.fold(0, (sum, item) => sum + item.count);

    // Draw center text
    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$totalCount\n',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          TextSpan(
            text: 'Total',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    final textOffset = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2,
    );

    textPainter.paint(canvas, textOffset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PieData {
  final Color color;
  final double percentage;
  final String label;
  final int count;

  PieData(this.color, this.percentage, this.label, this.count);
}

class EnhancedChartWidget extends StatefulWidget {
  final int selectedTab;
  final CrmLeadsCountModel? countsData;
  final ReportCounts? agentData;

  const EnhancedChartWidget({
    super.key,
    required this.selectedTab,
    this.countsData,
    this.agentData,
  });

  @override
  State<EnhancedChartWidget> createState() => _EnhancedChartWidgetState();
}

class _EnhancedChartWidgetState extends State<EnhancedChartWidget> {
  bool showAllStatus = false;

  @override
  Widget build(BuildContext context) {
    final data = _getChartData();
    final visibleItems = showAllStatus ? data : data.take(3).toList();

    return Column(
      children: [
        Container(
          height: 180,
          width: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CustomPaint(
            painter: PieChartPainter(
              widget.selectedTab,
              widget.countsData,
              widget.agentData,
            ),
          ),
        ),
        20.height,
        if (data.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Wrap(
                // alignment: WrapAlignment.end,
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...visibleItems.map((item) => _buildLegendItem(item)),
                  if (data.length > 3)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showAllStatus = !showAllStatus;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Icon(
                          showAllStatus
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.skyBlueBackgroundColor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<PieData> _getChartData() {
    if (widget.selectedTab == 0 && widget.countsData != null) {
      final dataList = widget.countsData!.data ?? [];

      if (dataList.isEmpty) return [];

      final total = dataList.fold(0, (sum, datum) => sum + (datum.count ?? 0));
      if (total == 0) return [];

      List<PieData> chartData = [];

      for (int i = 0; i < dataList.length; i++) {
        final datum = dataList[i];
        if (datum.count != null && datum.count! > 0) {
          final percentage = datum.count! / total;
          final color = _getColorForStatus(datum.status ?? '', i);
          final label = _capitalizeFirst(datum.status ?? '');

          chartData.add(PieData(color, percentage, label, datum.count!));
        }
      }

      return chartData;
    } else if (widget.selectedTab == 1) {
      final active = widget.agentData?.a ?? 0;
      final inactive = widget.agentData?.i ?? 0;
      final total = active + inactive;

      if (total == 0) return [];

      return [
        PieData(const Color(0xFF10B981), active / total, 'Active', active),
        PieData(
            const Color(0xFFEF4444), inactive / total, 'Inactive', inactive),
      ];
    } else if (widget.selectedTab == 2) {
      return [
        PieData(const Color(0xFF3B82F6), 0.60, 'Monthly', 300000),
        PieData(const Color(0xFF06B6D4), 0.25, 'Quarterly', 125000),
        PieData(const Color(0xFF84CC16), 0.15, 'Yearly', 75000),
      ];
    }

    return [];
  }

  Color _parseColor(String? colorString, Color fallback) {
    if (colorString == null || colorString.isEmpty) return fallback;
    String hex = colorString.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    try {
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return fallback;
    }
  }

  Color _getColorForStatus(String status, int index) {
    // If status is a hex color, use it
    final colorFromHex = _parseColor(status, Colors.transparent);
    if (colorFromHex != Colors.transparent) {
      return colorFromHex.withOpacity(0.85);
    }

    // Predefined palette of visually distinct colors
    const palette = [
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
      Color(0xFF06B6D4),
      Color(0xFFEC4899),
      Color(0xFF84CC16),
      Color(0xFF6366F1),
      Color(0xFFFB7185),
      Color(0xFF1F2937),
      Color(0xFF6B7280),
    ];

    if (index < palette.length) {
      return palette[index].withOpacity(0.85);
    }

    // Fallback: Generate unique color using HSL for extra statuses
    final hue = (index * 360 / 100) % 360;
    final color = HSLColor.fromAHSL(
      0.85,
      hue,
      0.65,
      0.55,
    ).toColor();

    return color;
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Widget _buildLegendItem(PieData data) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: data.color,
            shape: BoxShape.circle,
          ),
        ),
        8.width,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              ),
            ),
            Text(
              '${data.count} (${(data.percentage * 100).toStringAsFixed(2)}%)',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
