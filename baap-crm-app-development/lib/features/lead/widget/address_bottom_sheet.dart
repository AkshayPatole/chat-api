import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/constants/app_strings/app_strings.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';

class AddressBottomSheet extends StatelessWidget {
  final TextEditingController houseNameController;
  final TextEditingController stateController;
  final TextEditingController localityController;
  final TextEditingController countryController;
  final TextEditingController cityController;
  final TextEditingController zipCodeController;
  final GlobalKey<FormState> addressFormKey;

  const AddressBottomSheet({
    super.key,
    required this.houseNameController,
    required this.stateController,
    required this.localityController,
    required this.countryController,
    required this.cityController,
    required this.zipCodeController,
    required this.addressFormKey,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: addressFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleTextFormField(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                  FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
              ],
              hintText: AppStrings.house,
              title: AppStrings.houseText,
              controller: houseNameController,
            ),
            13.height,
            TitleTextFormField(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
                  FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
              ],
              hintText: AppStrings.locality,
              title: AppStrings.localityText,
              controller: localityController,
            ),
            13.height,
            TitleTextFormField(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
              ],
              hintText: AppStrings.city,
              title: AppStrings.cityText,
              controller: cityController,
            ),
            13.height,
            TitleTextFormField(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                   FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
              ],
              hintText: AppStrings.state,
              title: AppStrings.stateText,
              controller: stateController,
            ),
            13.height,
            TitleTextFormField(
              inputFormatters: [
                 FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                   FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
              ],
              hintText: AppStrings.country,
              title: AppStrings.countryText,
              controller: countryController,
            ),
            13.height,
            TitleTextFormField(
              hintText: AppStrings.zipCode,
              title: AppStrings.zipCodeText,
              controller: zipCodeController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              validator: (value) {
                final trimmedValue = value?.trim() ?? '';
                if (trimmedValue.isEmpty) {
                  return null; // optional
                } else if (!RegExp(r'^\d{6}$').hasMatch(trimmedValue)) {
                  return 'Enter a valid 6-digit ZIP code';
                }
                final RegExp zipCodeRegex =
                    RegExp(r'^([1-9]{1}[0-9]{5}|[1-9]{1}[0-9]{3}\s[0-9]{3})$');




                if (!zipCodeRegex.hasMatch(trimmedValue)) {
                  return 'Invalid zip code format';
                }
                return null;
              },
            ),
            15.height,
          ],
        ),
      ),
    );
  }
}
