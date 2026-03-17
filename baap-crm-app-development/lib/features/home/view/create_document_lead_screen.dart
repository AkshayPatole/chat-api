import 'package:baap_crm_app/features/home/controller/home_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/logger_service.dart';
import '../../../utils/navigation/route_manager.dart';

class CreateDocumentLeadScreen extends StatefulWidget {
  final Map<String, dynamic> response;
  const CreateDocumentLeadScreen({
    super.key,
    required this.response,
  });

  @override
  State<CreateDocumentLeadScreen> createState() =>
      _CreateDocumentLeadScreenState();
}

class _CreateDocumentLeadScreenState extends State<CreateDocumentLeadScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    HomeController homeController = Get.find<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        homeController.getMapAndSetToTextForm(data: widget.response);
      },
    );
  }

  // Validation function for name field
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Lead name is required';
    }

    // Check if name contains numbers
    if (RegExp(r'\d').hasMatch(value)) {
      return 'Name should not contain numbers';
    }

    // Check minimum length
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters long';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    HomeController homeController = Get.find<HomeController>();

    return Scaffold(
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.1,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 20.0, right: 20, top: 40),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        context.pop();
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(5.0),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 20,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    Text(
                      "Create Document Lead",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () async {
                        context.pop();
                        LoggerService.log('Camera button pressed');

                        HomeController homeController =
                            Get.find<HomeController>();
                        String? imagePath =
                            await homeController.openCameraAndGetImagePath();

                        if (imagePath != null) {
                          LoggerService.log(
                              'SUCCESS: Image saved at $imagePath');

                          Map<String, dynamic>? result = await homeController
                              .uploadDocumentAndGetInfo(imagePath);

                          if (result != null) {
                            LoggerService.log('API SUCCESS: Got document info');
                            result.forEach((key, value) {
                              LoggerService.log('$key: $value');
                            });

                            // ignore: use_build_context_synchronously
                            context.push(
                              AppRouter.createDocumentLead,
                              extra: result,
                            );
                          } else {
                            LoggerService.log(
                                'API FAILED: Could not process document');
                          }
                        } else {
                          LoggerService.log('FAILED: No image captured');
                        }
                      },
                      child: const Icon(
                        Icons.document_scanner,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    10.height,
                    GetBuilder<HomeController>(
                      builder: (controller) => TitleTextFormField(
                        controller: controller.documentLeadName,
                        hintText: "Lead Name",
                        title: "Lead Name",
                        isStarTitleRequired: true,
                        validator: _validateName,
                        inputFormatters: [
                          // Prevent numbers from being typed
                          FilteringTextInputFormatter.deny(RegExp(r'[0-9]'))
                        ],
                        // textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    20.height,
                    GetBuilder<HomeController>(
                      builder: (controller) => TitleTextFormField(
                        controller: controller.documentMobileNumber,
                        hintText: "Mobile Number",
                        title: "Lead Mobile Number",
                        isStarTitleRequired: true,
                        // validator: _validateMobileNumber,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter mobile number';
                          } else if (!RegExp(r'^[6-9][0-9]{9}$')
                              .hasMatch(value)) {
                            return 'Enter valid mobile number';
                          } else if (RegExp(r'^(.)\1{9}$').hasMatch(value)) {
                            return 'Mobile number cannot have all same digits';
                          }
                          return null;
                        },

                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                      ),
                    ),
                    20.height,
                    GetBuilder<HomeController>(
                      builder: (controller) => TitleTextFormField(
                        controller: controller.documentBusinessName,
                        hintText: "Business Name",
                        title: "Business Name (optional)",
                        isStarTitleRequired: false,
                        // validator: _validateName,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[a-zA-Z\s]')),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Please review the information before creating the lead",
                      style: AppTextStyle.largeHeader.copyWith(
                          color: AppColors.redColorDark, fontSize: 15),
                    ),
                    20.height,
                    PrimaryElevatedButton(
                      label: "Create Lead",
                      textColor: AppColors.white,
                      buttonColor: AppColors.skyBlueBackgroundColor,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.pop();
                          homeController.createSingleLead(
                              phoneNumber:
                                  homeController.documentMobileNumber.text,
                              leadName: homeController.documentLeadName.text,
                               businessName:    homeController.documentBusinessName.text);
                        } else {
                          // Show error message or handle invalid form
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please fix the errors above'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                    20.height,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
