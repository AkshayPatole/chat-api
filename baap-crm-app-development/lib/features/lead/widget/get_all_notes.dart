import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/lead_controller.dart';
import 'package:baap_crm_app/features/lead/widget/get_all_notes_bottom.dart';

class GetAllNotes extends StatelessWidget {
  final LeadDetailController controller;

  const GetAllNotes({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.getAllNotes();
      },
    );
    return SingleChildScrollView(
      child: GetBuilder<LeadDetailController>(
        id: controller.noteSectionKey,
        builder: (controller) {
          final notes = controller.notes?.data ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              10.height,
              Text(
                'Lead Notes',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: AppColors.textGreyColor,
                ),
              ),
              12.height,
              if (notes.isEmpty)
                _buildEmptyNoteView()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return _buildNoteCard(
                      context: context,
                      note: note,
                      message: note.message ?? 'No message',
                      date: controller.formatNoteDateTime(note.createdAt),
                      createdBy:
                          '${note.createdBy?.firstName ?? ''} ${note.createdBy?.lastName ?? ''}',
                      editedBy:
                          '${note.updatedBy?.firstName ?? ''} ${note.updatedBy?.lastName ?? ''}',
                      editedAt: controller.formatNoteDateTime(note.updatedAt),
                      isPublic: note.isPublic ?? true,
                      index: index,
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyNoteView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 48,
            color: AppColors.textGreyColor.withOpacity(0.2),
          ),
          16.height,
          Text(
            'No Notes Available',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              color: AppColors.textGreyColor,
            ),
          ),
          8.height,
          Text(
            'There are no notes for this lead yet.',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard({
    required BuildContext context,
    required dynamic note,
    required String message,
    required String date,
    required String createdBy,
    String? editedBy,
    String? editedAt,
    required bool isPublic,
    required int index,
  }) {
    final publicColors = [
      Colors.blue.shade50,
      Colors.yellow.shade50,
      Colors.purple.shade50,
    ];
    final privateColors = [Colors.red.shade50];
    final bgColor = (isPublic ? publicColors : privateColors)[
        index % (isPublic ? publicColors.length : privateColors.length)];

    final noteIcon = isPublic ? Icons.public : Icons.lock;
    final iconColor = isPublic ? Colors.blue.shade600 : Colors.red.shade600;

    final showOnlyCreatedBy = editedBy == null || editedBy == createdBy;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Row(
                children: [
                  Icon(noteIcon, size: 16, color: iconColor),
                  6.width,
                  Text(
                    isPublic ? 'Public' : 'Private',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: iconColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _openEditSheet(
                    context, note.id, message, createdBy, editedBy),
                child: Icon(Icons.edit,
                    size: 20, color: AppColors.black.withOpacity(0.5)),
              ),
            ],
          ),
          8.height,

          // Main message
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text("Message",
                        style: AppTextStyle.largeHeader.copyWith()),
                    content: Text(
                      message.trim().replaceAll("\n", " "),
                      style: AppTextStyle.mediumNormalText.copyWith(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text("Close",
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.skyBlueBackgroundColor,
                            )),
                      ),
                    ],
                  );
                },
              );
            },
            child: Text(
              message.trim().replaceAll("\n", " "),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: AppColors.greyTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          8.height,

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showOnlyCreatedBy) ...[
                _metaRow(createdBy, date),
              ] else ...[
                _metaRow('Created by: $createdBy', date),
                4.height,
                _metaRow('Edited by: $editedBy', editedAt ?? ''),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Row _metaRow(String left, String right) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            left,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            right,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.greyTextColor,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );

  void _openEditSheet(
    BuildContext context,
    String noteId,
    String initialMessage,
    String createdBy,
    String? updatedBy,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditNoteBottomSheet(
        noteId: noteId,
        initialMessage: initialMessage,
        updateBy: updatedBy.toString(),
      ),
    );
  }
}