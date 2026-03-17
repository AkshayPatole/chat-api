import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/lead_controller.dart';

class EditNoteBottomSheet extends StatefulWidget {
  final String initialMessage;
  final String noteId;
  final String updateBy;

  const EditNoteBottomSheet({
    super.key,
    required this.initialMessage,
    required this.noteId,
    required this.updateBy,
  });

  @override
  State<EditNoteBottomSheet> createState() => _EditNoteBottomSheetState();
}

class _EditNoteBottomSheetState extends State<EditNoteBottomSheet> {
  late TextEditingController _noteController;
  bool _hasError = false;
  String _errorMessage = '';
  
  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialMessage);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool _validateNote() {
    final noteText = _noteController.text.trim();
    
    if (noteText.isEmpty) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Note cannot be empty';
      });
      return false;
    }
    
    // Check if content has changed
    if (noteText == widget.initialMessage.trim()) {
      setState(() {
        _hasError = true;
        _errorMessage = 'No changes made to the note';
      });
      return false;
    }
    
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    return true;
  }

  void _onUpdatePressed(LeadDetailController controller) {
    if (_validateNote()) {
      controller.noteController.text = _noteController.text;
      controller.updateNote(noteId: widget.noteId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LeadDetailController>();

    return GetBuilder<LeadDetailController>(
      id: controller.noteSectionKey,
      builder: (controller) {
        final noteCreator = controller.notes?.data?.first.createdBy;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHandleBar(),
              20.height,
              _buildTitle(),
              20.height,
              _buildTextField(),
              if (_hasError) ...[
                8.height,
                _buildErrorMessage(),
              ],
              20.height,
              _buildMetadata(noteCreator),
              20.height,
              _buildButtons(controller),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandleBar() => Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _buildTitle() => Text(
        "Edit Note",
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.greyTextColor,
        ),
      );

  Widget _buildTextField() => TextField(
        controller: _noteController,
        maxLines: 5,
        onChanged: (value) {
          // Clear error when user starts typing
          if (_hasError && value.trim().isNotEmpty) {
            setState(() {
              _hasError = false;
              _errorMessage = '';
            });
          }
        },
        decoration: InputDecoration(
          hintText: "Enter your note here...",
          hintStyle: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor.withOpacity(0.7),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.greyTextColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: AppColors.skyBlueBackgroundColor,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.greyTextColor,
            ),
          ),
          contentPadding: const EdgeInsets.all(16),
        ),
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 16,
          color: AppColors.black,
        ),
      );

  Widget _buildErrorMessage() => Text(
        _errorMessage,
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 12,
          color: Colors.red,
          fontWeight: FontWeight.w500,
        ),
      );

  Widget _buildMetadata(dynamic creator) {
    final createdName =
        "${creator?.firstName ?? ''} ${creator?.lastName ?? ''}".trim();
    final isSameUser = createdName == widget.updateBy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (creator != null)
          Text(
            "Created by: $createdName",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (!isSameUser)
          Text(
            "Edited by: ${widget.updateBy}",
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              color: AppColors.textGreyColor,
            ),
          ),
      ],
    );
  }

  Widget _buildButtons(LeadDetailController controller) => Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.skyBlueBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  elevation: 2,
                ),
                onPressed: controller.isUpdating
                    ? null
                    : () => _onUpdatePressed(controller),
                child: controller.isUpdating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Update",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                      ),
              ),
            ),
          ),
          10.width,
          Expanded(
            child: PrimaryOutlinedButton(
              label: "Cancel",
              textColor: AppColors.skyBlueBackgroundColor,
              borderColor: AppColors.skyBlueBackgroundColor,
              onPressed: CommonBottomSheet.hideBottomSheet,
            ),
          ),
        ],
      );
}