import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../controller/lead_controller.dart';

class CreateActionWidget extends StatefulWidget {
  final LeadDetailController controller;
  final GlobalKey<FormState> formKey;

  const CreateActionWidget({
    super.key,
    required this.controller,
    required this.formKey,
  });

  @override
  State<CreateActionWidget> createState() => _CreateActionWidgetState();
}

class _CreateActionWidgetState extends State<CreateActionWidget> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (!_isInitialized) {
      widget.controller.setManualSelection(true);
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset:
          true, // Changed to true to allow keyboard resizing
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight -
                    MediaQuery.of(context).viewInsets.bottom,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: widget.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      12.height,
                      _buildActionDropdown(),
                      20.height,
                      _buildDateTimePicker(context),
                      26.height,
                      _buildManualAutomaticSection(),
                      15.height,
                      _buildMessagePart(),
                      26.height,
                      _buildAssigneeDropdown(),
                      26.height,
                      GetBuilder<LeadDetailController>(
                        id: widget.controller.createActionButtonKey,
                        builder: (controller) => PrimaryElevatedButton(
                          label: controller.isCreatingAction
                              ? "Creating..."
                              : "Create Action",
                          onPressed: () {
                            if (widget.formKey.currentState!.validate()) {
                              if (!controller.isCreatingAction) {
                                controller.createAction();
                              }
                            }
                          },
                          borderRadius: 10,
                          buttonColor: controller.isCreatingAction
                              ? AppColors.lightGrey
                              : AppColors.skyBlueBackgroundColor,
                          fontSize: 20,
                          textColor: AppColors.white,
                        ),
                      ),
                      60.height,
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            // Hide keyboard when going back
            FocusScope.of(context).unfocus();
            widget.controller.toggleCreateActionView(false);
          },
          child: const Icon(Icons.arrow_back),
        ),
        10.width,
        Text(
          'Create Action',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ).paddingSymmetric(vertical: 10),
      ],
    );
  }

  Widget _buildManualAutomaticSection() {
    return GetBuilder<LeadDetailController>(
      id: widget.controller.manualAutomaticKey,
      builder: (controller) => Row(
        children: [
          Checkbox(
            value: controller.isManualSelected,
            activeColor: AppColors.skyBlueBackgroundColor,
            onChanged: (value) {
              controller.setManualSelection(value ?? false);
            },
          ),
          GestureDetector(
            onTap: () => controller.setManualSelection(true),
            child: Text(
              'Manual',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GetBuilder<LeadDetailController>(
            id: controller.hideAutoMaticKey,
            builder: (controller) => !controller.hideAutomatic
                ? Row(
                    children: [
                      20.width,
                      Checkbox(
                        value: controller.isAutomaticSelected,
                        activeColor: AppColors.skyBlueBackgroundColor,
                        onChanged: (value) {
                          controller.setAutomaticSelection(value ?? false);
                        },
                      ),
                      GestureDetector(
                        onTap: () => controller.setAutomaticSelection(true),
                        child: Text(
                          'Automatic',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagePart() {
    return TitleTextFormField(
      hintText: "Enter message",
      isStarTitleRequired: true,
      controller: widget.controller.actionMessageController,
      title: "Message",
      maxLines: 4,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a message';
        }
        return null;
      },
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
      ),
    );
  }

  Widget _buildActionDropdown() {
    return GetBuilder<LeadDetailController>(
      id: widget.controller.id,
      builder: (controller) => TitleDropdownWidget(
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          if (value == null || value.toString().isEmpty) {
            return "Please select an action";
          }
          return null;
        },
        title: "Select Action",
        isTitleRequired: true,
        items: controller.actions,
        hintText: "Choose Action",
        selectedValue: controller.selectedAction,
        onChanged: (value) => controller.changeSelectedAction(value.toString()),
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimePicker(BuildContext context) {
    return GetBuilder<LeadDetailController>(
      id: widget.controller.pickDateKey,
      builder: (controller) {
        final bool hasDate = controller.selectedDateTime != null;
        final String text = hasDate ? controller.getFormattedDateTime() : '';

        return TitleTextFormField(
         
          title: "Select Date and Time",
          isStarTitleRequired: true,
          validator: (value) {
            if (controller.selectedDateTime == null) {
              return "Please select a date and time";
            } else if (controller.selectedDateTime!.isBefore(DateTime.now())) {
              return "Date and time must be in the future";
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.disabled,
          key: ValueKey(controller.selectedDateTime
              ?.millisecondsSinceEpoch), // Force rebuild when date changes
          readOnly: true,
          hintText: "Choose date and time",
          hintStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
          controller: controller.actionDateTimeController,
          usertextStyle: AppTextStyle.mediumNormalText.copyWith(
            color: hasDate ? AppColors.black : AppColors.textGreyColor,
          ),
          suffixIcon: InkWell(
            onTap: () => controller.showDateTimePicker(context),
            child: Icon(
              Icons.calendar_month,
              color: AppColors.skyBlueBackgroundColor,
            ),
            
          ),

           border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
          ),

        );
      },
    );
  }

  Widget _buildAssigneeDropdown() {
    return GetBuilder<LeadDetailController>(
      id: widget.controller.selectedAssignToKey,
      builder: (controller) => TitleDropdownWidget(
        title: "Assign To",
        isTitleRequired: true,
        // isOptional: true,
        hintText: "Choose Member",
        items: controller.membersList,
        selectedValue: controller.selectedActionAssignTo,
        onChanged: (value) =>
            controller.changeSelectedAssignee(value.toString()),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Please select member";
          }
          return null;
        },
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor,width: 2.0),
        ),
      ),
    );
  }
}
