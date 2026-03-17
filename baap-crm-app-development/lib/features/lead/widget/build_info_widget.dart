import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/widgets.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class BuildInfoWidget extends StatelessWidget {
  final String label;
  final String value;
  const BuildInfoWidget({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 15,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.bold),
               
        ),
        5.height,
        Text(
          value,
          maxLines: 2,
          style: AppTextStyle.mediumNormalText
              .copyWith(fontSize: 15, fontWeight: FontWeight.w700,overflow: TextOverflow.ellipsis,),
        ),
        
      ],
    );
  }
}
