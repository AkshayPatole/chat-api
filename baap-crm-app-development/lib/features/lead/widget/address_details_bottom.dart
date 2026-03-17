import 'package:baap_crm_app/features/lead/widget/address_bottom_sheet.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/lead_controller.dart';

class AddressDetailsBottom extends StatefulWidget {
  final LeadDetailController controller;

  const AddressDetailsBottom({super.key, required this.controller});

  @override
  State<AddressDetailsBottom> createState() => _AddressDetailsBottomState();
}

class _AddressDetailsBottomState extends State<AddressDetailsBottom> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Column(
            children: [
              10.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                      onTap: () {
                        CommonBottomSheet.hideBottomSheet();
                      },
                      child: SvgPicture.asset(AppImages.bottomSheetCloseIcon))
                ],
              ),
              10.height,
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  children: [
                    Text(
                      "Address Details",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.height,
          Expanded(
            child: SingleChildScrollView(
              child: AddressBottomSheet(
                addressFormKey: widget.controller.addressFormKey,
                houseNameController: widget.controller.houseNameController,
                stateController: widget.controller.stateController,
                localityController: widget.controller.localityController,
                countryController: widget.controller.countryController,
                cityController: widget.controller.cityController,
                zipCodeController: widget.controller.zipCodeController,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: InkWell(
        onTap: () {
          Map<String, dynamic> data = {};

          void addIfChanged({
            required Map<String, dynamic> map,
            required String key,
            required String? value,
            required String firstValue,
          }) {
            if (value != null && value.trim() != firstValue.trim()) {
              map[key] = value.trim();
            }
          }

          final controller = widget.controller;

          addIfChanged(
              map: data,
              key: "address_line_1",
              value: controller.houseNameController.text,
              firstValue: controller.leadHouseOrBlg);
          addIfChanged(
              map: data,
              key: "address_line_2",
              value: controller.localityController.text,
              firstValue: controller.leadLocality);
          addIfChanged(
            map: data,
            key: "state",
            value: controller.stateController.text,
            firstValue: controller.leadState,
          );
          addIfChanged(
            map: data,
            key: "country",
            value: controller.countryController.text,
            firstValue: controller.leadCountry,
          );
          addIfChanged(
            map: data,
            key: "city",
            value: controller.cityController.text,
            firstValue: controller.leadCity,
          );
          addIfChanged(
            map: data,
            key: "zip_code",
            value: controller.zipCodeController.text,
            firstValue: controller.leadZipCode,
          );
          if (data.isNotEmpty) {
            if (controller.addressFormKey.currentState!.validate()) {
              controller.leadUpdate(data: data);
              CommonBottomSheet.hideBottomSheet();
            }
          } else {
            ToastServices.error("No Changes", "No address updates were made.");
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(right: 16, left: 16, bottom: 35),
          child: Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.skyBlueBackgroundColor,
            ),
            child: Center(
              child: Text(
                "update",
                style: AppTextStyle.mediumNormalText
                    .copyWith(fontSize: 20, color: AppColors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
