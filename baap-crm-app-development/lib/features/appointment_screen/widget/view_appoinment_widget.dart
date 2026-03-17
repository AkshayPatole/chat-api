// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:office_book_app/features/appointment_screen/controller/appointment_controller.dart';
// import 'package:office_book_app/features/book_appoinment/controller/book_appoinment_controller.dart';
// import 'package:office_book_app/utils/extension/sized_box_extension.dart';
// import 'package:office_book_app/utils/mic/office_book_webluncher.dart';

// import '../../../utils/constants/app_colors.dart';
// import '../../../utils/constants/app_images.dart';
// import '../../../utils/logger_service.dart';
// import '../../../utils/themes/app_text_style.dart';
// import '../../../utils/widgets/buttons/primary_elevated_button.dart';
// import '../../../utils/widgets/hc_normal_appbar_widget.dart';

// class ViewAppointmentWidget extends StatefulWidget {
//   final String taskId;

//   const ViewAppointmentWidget({super.key, required this.taskId});

//   @override
//   State<ViewAppointmentWidget> createState() => _ViewAppointmentWidgetState();
// }

// class _ViewAppointmentWidgetState extends State<ViewAppointmentWidget> {
//   late GetAllAppoinmentController appoinmentController;
//   late TextEditingController _updateMessageController;

//   String? _selectedStatus;

//   // Track which attachments are expanded
//   Set<int> expandedAttachments = <int>{};

//   @override
//   void initState() {
//     super.initState();
//     appoinmentController = Get.find<GetAllAppoinmentController>();
//     _updateMessageController = TextEditingController();
//     // Fetch task data when the widget initializes
//     appoinmentController.getAllTaskDataById(widget.taskId);
//   }

//   // Helper method to map API status to dropdown values
//   String? _mapApiStatusToDropdownValue(String? apiStatus) {
//     if (apiStatus == null) return "new";

//     final statusMap = {
//       'new': 'new',
//       'todo': 'new',
//       'to do': 'new',
//       'pending': 'new',
//       'open': 'new',
//       'inprogress': 'inProgress',
//       'in progress': 'inProgress',
//       'in_progress': 'inProgress',
//       'progress': 'inProgress',
//       'working': 'inProgress',
//       'review': 'review',
//       'in review': 'review',
//       'in_review': 'review',
//       'reviewing': 'review',
//       'done': 'completed',
//       'completed': 'completed',
//       'finished': 'completed',
//       'closed': 'completed',
//       'complete': 'completed',
//       'blocked': 'blocked',
//     };

//     // Try to map the API status to dropdown values
//     return statusMap[apiStatus.toLowerCase()] ?? "new";
//   }

//   // Helper method to map dropdown values to display names
//   String _getDropdownDisplayName(String dropdownValue) {
//     final displayMap = {
//       'new': 'To Do',
//       'inProgress': 'In Progress',
//       'review': 'Review',
//       'completed': 'Done',
//       'blocked': 'Blocked',
//     };

//     return displayMap[dropdownValue] ?? dropdownValue;
//   }

//   // Helper method to get display status for UI
//   String _getDisplayStatus(String? apiStatus) {
//     if (apiStatus == null) return "To Do";

//     final displayStatusMap = {
//       'new': 'To Do',
//       'todo': 'To Do',
//       'to do': 'To Do',
//       'pending': 'To Do',
//       'open': 'To Do',
//       'inprogress': 'In Progress',
//       'in progress': 'In Progress',
//       'in_progress': 'In Progress',
//       'progress': 'In Progress',
//       'working': 'In Progress',
//       'review': 'Review',
//       'in review': 'Review',
//       'in_review': 'Review',
//       'reviewing': 'Review',
//       'done': 'Done',
//       'completed': 'Done',
//       'finished': 'Done',
//       'closed': 'Done',
//       'complete': 'Done',
//     };

//     // Return mapped display status or capitalize the original
//     return displayStatusMap[apiStatus.toLowerCase()] ??
//         StringCasingExtension(apiStatus).capitalizeFirst();
//   }

//   // Helper method to ensure dropdown value is valid
//   String? _getValidDropdownValue(String? value) {
//     const validValues = ["new", "inProgress", "review", "completed", "blocked"];
//     if (value != null && validValues.contains(value)) {
//       return value;
//     }
//     return null; // This will show the hint text
//   }

//   // Helper method to get dropdown items
//   List<DropdownMenuItem<String>> _getDropdownItems() {
//     const statusList = ["new", "inProgress", "review", "completed", "blocked"];

//     return statusList.map((String status) {
//       return DropdownMenuItem<String>(
//         value: status,
//         child: Row(
//           children: [
//             Container(
//               width: 12,
//               height: 12,
//               decoration: BoxDecoration(
//                 color: _getStatusColorFromDropdownValue(status),
//                 shape: BoxShape.circle,
//               ),
//             ),
//             10.width,
//             Text(
//               _getDropdownDisplayName(status),
//               style:
//                   AppTextStyle.smallNormalText.copyWith(color: AppColors.white),
//             ),
//           ],
//         ),
//       );
//     }).toList();
//   }

//   // Helper method to get status color from dropdown value
//   Color _getStatusColorFromDropdownValue(String dropdownValue) {
//     switch (dropdownValue) {
//       case 'new':
//         return AppColors.textGreyColor;
//       case 'inProgress':
//         return Colors.orange;
//       case 'review':
//         return Colors.blue;
//       case 'completed':
//         return Colors.green;
//       case 'blocked':
//         return Colors.red;
//       default:
//         return AppColors.parentBgColor;
//     }
//   }

//   @override
//   void dispose() {
//     _updateMessageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.parentBgColor,
//       body: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 20.height,
//                 HcNormalAppbarWidget(
//                   title: "TASK DETAILS",
//                   textColor: AppColors.white,
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: Container(
//               margin: const EdgeInsets.only(top: 10),
//               decoration: const BoxDecoration(
//                 color: AppColors.backgroundColor,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(30),
//                   topRight: Radius.circular(30),
//                 ),
//               ),
//               child: GetBuilder<TaskController>(
//                 id: TaskController.taskDataByIdWidgetKey,
//                 builder: (controller) {
//                   // Show loading indicator
//                   if (controller.isLoading) {
//                     return const Center(
//                       child: CircularProgressIndicator(
//                         color: AppColors.parentBgColor,
//                       ),
//                     );
//                   }

//                   // Show error message
//                   if (controller.hasError) {
//                     return Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             controller.errorMessage,
//                             style: AppTextStyle.smallNormalText.copyWith(
//                               color: AppColors.textGreyColor,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                           20.height,
//                           PrimaryElevatedButton(
//                             label: "Retry",
//                             onPressed: () =>
//                                 controller.getAllTaskDataById(widget.taskId),
//                             buttonColor: AppColors.parentBgColor,
//                           ),
//                         ],
//                       ),
//                     );
//                   }

//                   // Get task data
//                   final taskData =
//                       controller.getAllTaskModelById?.data?.isNotEmpty == true
//                           ? controller.getAllTaskModelById!.data!.first
//                           : null;

//                   if (taskData == null) {
//                     return const Center(
//                       child: Text(
//                         "Task not found",
//                         style: TextStyle(color: AppColors.textGreyColor),
//                       ),
//                     );
//                   }

//                   // Set initial status if not set - map API status to dropdown values
//                   if (_selectedStatus == null) {
//                     _selectedStatus =
//                         _mapApiStatusToDropdownValue(taskData.status);
//                     LoggerService.log(
//                         "Initial status mapping: API '${taskData.status}' -> Dropdown '${_selectedStatus}' -> Display '${_getDropdownDisplayName(_selectedStatus ?? 'new')}'");
//                   }

//                   return Column(
//                     children: [
//                       Expanded(
//                         child: Padding(
//                           padding: const EdgeInsets.all(20.0),
//                           child: SingleChildScrollView(
//                             physics: const BouncingScrollPhysics(),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 // Task Title
//                                 Text(
//                                   StringCasingExtension(
//                                           taskData.title ?? "Unknown Task")
//                                       .capitalizeFirst(),
//                                   style: AppTextStyle.mediumHeader.copyWith(
//                                       color: AppColors.white,
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                                 10.height,

//                                 // Task Description
//                                 Text(
//                                   StringCasingExtension(taskData.taskDetails ??
//                                           "No description available")
//                                       .capitalizeFirst(),
//                                   style: AppTextStyle.smallNormalText.copyWith(
//                                     color: AppColors.textGreyColor,
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.w300,
//                                   ),
//                                 ),
//                                 20.height,

//                                 // Priority and Status Row
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Priority",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w400),
//                                           ),
//                                           5.height,
//                                           Container(
//                                             padding: const EdgeInsets.symmetric(
//                                                 horizontal: 8, vertical: 4),
//                                             decoration: BoxDecoration(
//                                               color: _getPriorityColor(
//                                                   taskData.priority ??
//                                                       "Medium"),
//                                               borderRadius:
//                                                   BorderRadius.circular(6),
//                                             ),
//                                             child: Text(
//                                               StringCasingExtension(
//                                                       taskData.priority ??
//                                                           "Medium")
//                                                   .capitalizeFirst(),
//                                               style: AppTextStyle.mediumHeader
//                                                   .copyWith(
//                                                       color: AppColors.white,
//                                                       fontSize: 14,
//                                                       fontWeight:
//                                                           FontWeight.bold),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Current Status",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w300),
//                                           ),
//                                           5.height,
//                                           Container(
//                                             padding: const EdgeInsets.symmetric(
//                                                 horizontal: 8, vertical: 4),
//                                             decoration: BoxDecoration(
//                                               color: _getStatusColor(
//                                                   taskData.status ?? "To Do"),
//                                               borderRadius:
//                                                   BorderRadius.circular(6),
//                                             ),
//                                             child: Text(
//                                               _getDisplayStatus(
//                                                   taskData.status),
//                                               style: AppTextStyle.mediumHeader
//                                                   .copyWith(
//                                                       color: AppColors.white,
//                                                       fontSize: 14,
//                                                       fontWeight:
//                                                           FontWeight.bold),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 20.height,

//                                 // Dates Row
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Start Date",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w400),
//                                           ),
//                                           Text(
//                                             _formatDate(taskData.startDate),
//                                             style: AppTextStyle.mediumHeader
//                                                 .copyWith(
//                                                     color: AppColors.white,
//                                                     fontSize: 16,
//                                                     fontWeight:
//                                                         FontWeight.bold),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Due Date",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w300),
//                                           ),
//                                           Text(
//                                             _formatDate(
//                                                 taskData.dueDate?.toString()),
//                                             style: AppTextStyle.mediumHeader
//                                                 .copyWith(
//                                                     color: AppColors.white,
//                                                     fontSize: 16,
//                                                     fontWeight:
//                                                         FontWeight.bold),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 20.height,

//                                 // Assigned By and To
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Assigned By",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w400),
//                                           ),
//                                           Text(
//                                             _getCapitalizedFullName(
//                                                 taskData.assignedBy),
//                                             style: AppTextStyle.mediumHeader
//                                                 .copyWith(
//                                                     color: AppColors.white,
//                                                     fontSize: 16,
//                                                     fontWeight:
//                                                         FontWeight.bold),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "Assigned To",
//                                             style: AppTextStyle.smallNormalText
//                                                 .copyWith(
//                                                     color:
//                                                         AppColors.textGreyColor,
//                                                     fontSize: 15,
//                                                     fontWeight:
//                                                         FontWeight.w300),
//                                           ),
//                                           Text(
//                                             _getCapitalizedFullName(
//                                                 taskData.assignedTo),
//                                             style: AppTextStyle.mediumHeader
//                                                 .copyWith(
//                                                     color: AppColors.white,
//                                                     fontSize: 16,
//                                                     fontWeight:
//                                                         FontWeight.bold),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 20.height,

//                                 // Department info
//                                 if (taskData.department != null) ...[
//                                   Row(
//                                     children: [
//                                       Expanded(
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               "Department",
//                                               style: AppTextStyle
//                                                   .smallNormalText
//                                                   .copyWith(
//                                                       color: AppColors
//                                                           .textGreyColor,
//                                                       fontSize: 15,
//                                                       fontWeight:
//                                                           FontWeight.w400),
//                                             ),
//                                             Text(
//                                               StringCasingExtension(taskData
//                                                           .department?.name ??
//                                                       "Unknown")
//                                                   .capitalizeFirst(),
//                                               style: AppTextStyle.mediumHeader
//                                                   .copyWith(
//                                                       color: AppColors.white,
//                                                       fontSize: 16,
//                                                       fontWeight:
//                                                           FontWeight.bold),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   20.height,
//                                 ],

//                                 // Custom Fields Section - NEW ADDITION
//                                 if (taskData.customField != null) ...[
//                                   Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         "Custom Fields",
//                                         style: AppTextStyle.smallNormalText
//                                             .copyWith(
//                                                 color: AppColors.textGreyColor,
//                                                 fontSize: 15,
//                                                 fontWeight: FontWeight.w400),
//                                       ),
//                                       10.height,
//                                       Container(
//                                         width: double.infinity,
//                                         padding: const EdgeInsets.all(16),
//                                         decoration: BoxDecoration(
//                                           color: AppColors.cardBackgroundColor
//                                               .withOpacity(0.6),
//                                           borderRadius:
//                                               BorderRadius.circular(12),
//                                           border: Border.all(
//                                             color: AppColors.parentBgColor
//                                                 .withOpacity(0.3),
//                                             width: 1,
//                                           ),
//                                         ),
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             // Check if customField is a Map or has specific properties
//                                             if (taskData.customField
//                                                 is Map) ...[
//                                               // Handle when customField is a Map
//                                               ...(taskData.customField as Map)
//                                                   .entries
//                                                   .map((entry) {
//                                                 return Padding(
//                                                   padding:
//                                                       const EdgeInsets.only(
//                                                           bottom: 12),
//                                                   child: Column(
//                                                     crossAxisAlignment:
//                                                         CrossAxisAlignment
//                                                             .start,
//                                                     children: [
//                                                       Row(
//                                                         children: [
//                                                           Container(
//                                                             padding:
//                                                                 const EdgeInsets
//                                                                     .symmetric(
//                                                                     horizontal:
//                                                                         8,
//                                                                     vertical:
//                                                                         4),
//                                                             decoration:
//                                                                 BoxDecoration(
//                                                               color: AppColors
//                                                                   .parentBgColor
//                                                                   .withOpacity(
//                                                                       0.2),
//                                                               borderRadius:
//                                                                   BorderRadius
//                                                                       .circular(
//                                                                           6),
//                                                             ),
//                                                             child: Text(
//                                                               StringCasingExtension(entry
//                                                                       .key
//                                                                       .toString()
//                                                                       .replaceAll(
//                                                                           '_',
//                                                                           ' '))
//                                                                   .capitalizeFirst(),
//                                                               style: AppTextStyle
//                                                                   .smallNormalText
//                                                                   .copyWith(
//                                                                 color: AppColors
//                                                                     .parentBgColor,
//                                                                 fontSize: 12,
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .w600,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                       8.height,
//                                                       Container(
//                                                         width: double.infinity,
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .all(12),
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           color: AppColors
//                                                               .backgroundColor
//                                                               .withOpacity(0.8),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(8),
//                                                           border: Border.all(
//                                                             color: AppColors
//                                                                 .textGreyColor
//                                                                 .withOpacity(
//                                                                     0.2),
//                                                           ),
//                                                         ),
//                                                         child: Text(
//                                                           StringCasingExtension(
//                                                                   entry.value
//                                                                       .toString())
//                                                               .capitalizeFirst(),
//                                                           style: AppTextStyle
//                                                               .smallNormalText
//                                                               .copyWith(
//                                                             color:
//                                                                 AppColors.white,
//                                                             fontSize: 14,
//                                                             fontWeight:
//                                                                 FontWeight.w400,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 );
//                                               }).toList(),
//                                             ] else if (taskData.customField
//                                                     ?.updateMessage !=
//                                                 null) ...[
//                                               // Handle when customField has updateMessage property
//                                               Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Row(
//                                                     children: [
//                                                       Container(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 8,
//                                                                 vertical: 4),
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           color: AppColors
//                                                               .parentBgColor
//                                                               .withOpacity(0.2),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(6),
//                                                         ),
//                                                         child: Text(
//                                                           "Update Message",
//                                                           style: AppTextStyle
//                                                               .smallNormalText
//                                                               .copyWith(
//                                                             color: AppColors
//                                                                 .parentBgColor,
//                                                             fontSize: 12,
//                                                             fontWeight:
//                                                                 FontWeight.w600,
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                   8.height,
//                                                   Container(
//                                                     width: double.infinity,
//                                                     padding:
//                                                         const EdgeInsets.all(
//                                                             12),
//                                                     decoration: BoxDecoration(
//                                                       color: AppColors
//                                                           .backgroundColor
//                                                           .withOpacity(0.8),
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                               8),
//                                                       border: Border.all(
//                                                         color: AppColors
//                                                             .textGreyColor
//                                                             .withOpacity(0.2),
//                                                       ),
//                                                     ),
//                                                     child: Text(
//                                                       StringCasingExtension(taskData
//                                                                   .customField
//                                                                   ?.updateMessage ??
//                                                               "No message")
//                                                           .capitalizeFirst(),
//                                                       style: AppTextStyle
//                                                           .smallNormalText
//                                                           .copyWith(
//                                                         color: AppColors.white,
//                                                         fontSize: 14,
//                                                         fontWeight:
//                                                             FontWeight.w400,
//                                                       ),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ] else ...[
//                                               // Fallback for other custom field structures
//                                               Container(
//                                                 padding:
//                                                     const EdgeInsets.all(12),
//                                                 decoration: BoxDecoration(
//                                                   color: AppColors
//                                                       .backgroundColor
//                                                       .withOpacity(0.8),
//                                                   borderRadius:
//                                                       BorderRadius.circular(8),
//                                                 ),
//                                                 child: Row(
//                                                   children: [
//                                                     const Icon(
//                                                       Icons.info_outline,
//                                                       size: 16,
//                                                       color: AppColors
//                                                           .textGreyColor,
//                                                     ),
//                                                     8.width,
//                                                     Text(
//                                                       "Custom data available",
//                                                       style: AppTextStyle
//                                                           .smallNormalText
//                                                           .copyWith(
//                                                         color: AppColors
//                                                             .textGreyColor,
//                                                         fontSize: 14,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ],
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   20.height,
//                                 ],

//                                 // Tags Section
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       "Tags",
//                                       style: AppTextStyle.smallNormalText
//                                           .copyWith(
//                                               color: AppColors.textGreyColor,
//                                               fontSize: 15,
//                                               fontWeight: FontWeight.w400),
//                                     ),
//                                     10.height,
//                                     if (taskData.tags != null &&
//                                         taskData.tags!.isNotEmpty) ...[
//                                       Wrap(
//                                         spacing: 8,
//                                         runSpacing: 8,
//                                         children: taskData.tags!.map((tag) {
//                                           return Container(
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 12,
//                                               vertical: 6,
//                                             ),
//                                             decoration: BoxDecoration(
//                                               color: AppColors.parentBgColor
//                                                   .withOpacity(0.2),
//                                               borderRadius:
//                                                   BorderRadius.circular(20),
//                                               border: Border.all(
//                                                 color: AppColors.parentBgColor,
//                                                 width: 1,
//                                               ),
//                                             ),
//                                             child: Row(
//                                               mainAxisSize: MainAxisSize.min,
//                                               children: [
//                                                 const Icon(
//                                                   Icons.tag,
//                                                   size: 14,
//                                                   color:
//                                                       AppColors.parentBgColor,
//                                                 ),
//                                                 5.width,
//                                                 Text(
//                                                   StringCasingExtension(tag)
//                                                       .capitalizeFirst(),
//                                                   style: AppTextStyle
//                                                       .smallNormalText
//                                                       .copyWith(
//                                                     color: AppColors.white,
//                                                     fontSize: 14,
//                                                     fontWeight: FontWeight.w500,
//                                                   ),
//                                                 ),
//                                               ],
//                                             ),
//                                           );
//                                         }).toList(),
//                                       ),
//                                     ] else ...[
//                                       Container(
//                                         padding: const EdgeInsets.all(12),
//                                         decoration: BoxDecoration(
//                                           color: AppColors.cardBackgroundColor
//                                               .withOpacity(0.5),
//                                           borderRadius:
//                                               BorderRadius.circular(8),
//                                           border: Border.all(
//                                             color: AppColors.textGreyColor
//                                                 .withOpacity(0.3),
//                                           ),
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             const Icon(
//                                               Icons.tag_faces,
//                                               size: 16,
//                                               color: AppColors.textGreyColor,
//                                             ),
//                                             8.width,
//                                             Text(
//                                               "No tags added",
//                                               style: AppTextStyle
//                                                   .smallNormalText
//                                                   .copyWith(
//                                                 color: AppColors.textGreyColor
//                                                     .withOpacity(0.7),
//                                                 fontSize: 14,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                                 20.height,

//                                 // Attachments Section - UPDATED TO USE EXTENSIONS
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       "Attachments",
//                                       style: AppTextStyle.smallNormalText
//                                           .copyWith(
//                                               color: AppColors.textGreyColor,
//                                               fontSize: 15,
//                                               fontWeight: FontWeight.w400),
//                                     ),
//                                     10.height,
//                                     if (taskData.attachments != null &&
//                                         taskData.attachments!.isNotEmpty) ...[
//                                       Column(
//                                         children: taskData.attachments!
//                                             .asMap()
//                                             .entries
//                                             .map((entry) {
//                                           int index = entry.key;
//                                           var attachment = entry.value;
//                                           String filename =
//                                               attachment.filename ?? "";
//                                           bool isExpanded = expandedAttachments
//                                               .contains(index);
//                                           bool isImage = filename
//                                               .isImageFile(); // Using extension method

//                                           return Container(
//                                             margin: const EdgeInsets.only(
//                                                 bottom: 8),
//                                             padding: const EdgeInsets.all(12),
//                                             decoration: BoxDecoration(
//                                               color: AppColors
//                                                   .cardBackgroundColor
//                                                   .withOpacity(0.8),
//                                               borderRadius:
//                                                   BorderRadius.circular(10),
//                                               border: Border.all(
//                                                 color: filename
//                                                     .getFileColor()
//                                                     .withOpacity(
//                                                         0.3), // Using extension
//                                                 width: 1,
//                                               ),
//                                             ),
//                                             child: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 // File header row
//                                                 Row(
//                                                   children: [
//                                                     // File icon based on file type using extension
//                                                     Container(
//                                                       padding:
//                                                           const EdgeInsets.all(
//                                                               8),
//                                                       decoration: BoxDecoration(
//                                                         color: filename
//                                                             .getFileColor()
//                                                             .withOpacity(
//                                                                 0.2), // Using extension
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(8),
//                                                       ),
//                                                       child: Icon(
//                                                         filename
//                                                             .getFileIcon(), // Using extension method
//                                                         size: 20,
//                                                         color: filename
//                                                             .getFileColor(), // Using extension method
//                                                       ),
//                                                     ),
//                                                     12.width,
//                                                     // File details
//                                                     Expanded(
//                                                       child: Column(
//                                                         crossAxisAlignment:
//                                                             CrossAxisAlignment
//                                                                 .start,
//                                                         children: [
//                                                           Text(
//                                                             filename.isEmpty
//                                                                 ? "Unknown file"
//                                                                 : StringCasingExtension(
//                                                                         filename)
//                                                                     .capitalizeFirst(),
//                                                             style: AppTextStyle
//                                                                 .smallNormalText
//                                                                 .copyWith(
//                                                               color: AppColors
//                                                                   .white,
//                                                               fontSize: 14,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w500,
//                                                             ),
//                                                             maxLines: 2,
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                           ),
//                                                           4.height,
//                                                           Row(
//                                                             children: [
//                                                               // File extension using extension method
//                                                               Text(
//                                                                 filename
//                                                                     .getFileExtension()
//                                                                     .toUpperCase(), // Using extension method
//                                                                 style: AppTextStyle
//                                                                     .smallNormalText
//                                                                     .copyWith(
//                                                                   color: AppColors
//                                                                       .textGreyColor,
//                                                                   fontSize: 12,
//                                                                   fontWeight:
//                                                                       FontWeight
//                                                                           .w400,
//                                                                 ),
//                                                               ),
//                                                               8.width,
//                                                               // File category badge using extension
//                                                               Container(
//                                                                 padding: const EdgeInsets
//                                                                     .symmetric(
//                                                                     horizontal:
//                                                                         6,
//                                                                     vertical:
//                                                                         2),
//                                                                 decoration:
//                                                                     BoxDecoration(
//                                                                   color: filename
//                                                                       .getFileColor()
//                                                                       .withOpacity(
//                                                                           0.2),
//                                                                   borderRadius:
//                                                                       BorderRadius
//                                                                           .circular(
//                                                                               4),
//                                                                 ),
//                                                                 child: Text(
//                                                                   StringCasingExtension(
//                                                                           filename
//                                                                               .getFileCategory())
//                                                                       .capitalizeFirst(),
//                                                                   style: AppTextStyle
//                                                                       .smallNormalText
//                                                                       .copyWith(
//                                                                     color: filename
//                                                                         .getFileColor(),
//                                                                     fontSize:
//                                                                         10,
//                                                                     fontWeight:
//                                                                         FontWeight
//                                                                             .w600,
//                                                                   ),
//                                                                 ),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                     8.width,
//                                                     // View/Collapse button
//                                                     GestureDetector(
//                                                       onTap: () =>
//                                                           _toggleAttachmentExpansion(
//                                                               index),
//                                                       child: Container(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 12,
//                                                                 vertical: 6),
//                                                         decoration:
//                                                             BoxDecoration(
//                                                           color: isExpanded
//                                                               ? Colors.orange
//                                                               : filename
//                                                                   .getFileColor(),
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(6),
//                                                         ),
//                                                         child: Row(
//                                                           mainAxisSize:
//                                                               MainAxisSize.min,
//                                                           children: [
//                                                             Icon(
//                                                               isExpanded
//                                                                   ? Icons
//                                                                       .expand_less
//                                                                   : Icons
//                                                                       .expand_more,
//                                                               size: 14,
//                                                               color: AppColors
//                                                                   .white,
//                                                             ),
//                                                             4.width,
//                                                             Text(
//                                                               isExpanded
//                                                                   ? "Hide"
//                                                                   : "View",
//                                                               style: AppTextStyle
//                                                                   .smallNormalText
//                                                                   .copyWith(
//                                                                 color: AppColors
//                                                                     .white,
//                                                                 fontSize: 12,
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .w500,
//                                                               ),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),

//                                                 // Expanded content (image preview)
//                                                 if (isExpanded) ...[
//                                                   15.height,
//                                                   if (isImage &&
//                                                       attachment.url !=
//                                                           null) ...[
//                                                     // Image preview
//                                                     Container(
//                                                       width: double.infinity,
//                                                       constraints:
//                                                           const BoxConstraints(
//                                                         maxHeight:
//                                                             300, // Limit image height
//                                                       ),
//                                                       decoration: BoxDecoration(
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(8),
//                                                         border: Border.all(
//                                                           color: filename
//                                                               .getFileColor()
//                                                               .withOpacity(0.3),
//                                                         ),
//                                                       ),
//                                                       child: ClipRRect(
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(8),
//                                                         child: Image.network(
//                                                           attachment.url!,
//                                                           fit: BoxFit.contain,
//                                                           loadingBuilder: (context,
//                                                               child,
//                                                               loadingProgress) {
//                                                             if (loadingProgress ==
//                                                                 null)
//                                                               return child;
//                                                             return Container(
//                                                               height: 150,
//                                                               child: Center(
//                                                                 child:
//                                                                     CircularProgressIndicator(
//                                                                   color: filename
//                                                                       .getFileColor(),
//                                                                   value: loadingProgress
//                                                                               .expectedTotalBytes !=
//                                                                           null
//                                                                       ? loadingProgress
//                                                                               .cumulativeBytesLoaded /
//                                                                           loadingProgress
//                                                                               .expectedTotalBytes!
//                                                                       : null,
//                                                                 ),
//                                                               ),
//                                                             );
//                                                           },
//                                                           errorBuilder:
//                                                               (context, error,
//                                                                   stackTrace) {
//                                                             return Container(
//                                                               height: 100,
//                                                               decoration:
//                                                                   BoxDecoration(
//                                                                 color: AppColors
//                                                                     .cardBackgroundColor,
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             8),
//                                                               ),
//                                                               child: Center(
//                                                                 child: Column(
//                                                                   mainAxisAlignment:
//                                                                       MainAxisAlignment
//                                                                           .center,
//                                                                   children: [
//                                                                     const Icon(
//                                                                       Icons
//                                                                           .error_outline,
//                                                                       color: AppColors
//                                                                           .textGreyColor,
//                                                                       size: 32,
//                                                                     ),
//                                                                     8.height,
//                                                                     Text(
//                                                                       "Failed to load image",
//                                                                       style: AppTextStyle
//                                                                           .smallNormalText
//                                                                           .copyWith(
//                                                                         color: AppColors
//                                                                             .textGreyColor,
//                                                                         fontSize:
//                                                                             12,
//                                                                       ),
//                                                                     ),
//                                                                   ],
//                                                                 ),
//                                                               ),
//                                                             );
//                                                           },
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     10.height,
//                                                     // Action buttons row
//                                                     Row(
//                                                       children: [
//                                                         // Open externally button
//                                                         Expanded(
//                                                           child:
//                                                               GestureDetector(
//                                                             onTap: () =>
//                                                                 _openAttachmentExternally(
//                                                                     attachment
//                                                                             .url ??
//                                                                         ""),
//                                                             child: Container(
//                                                               padding:
//                                                                   const EdgeInsets
//                                                                       .symmetric(
//                                                                       vertical:
//                                                                           8),
//                                                               decoration:
//                                                                   BoxDecoration(
//                                                                 color: AppColors
//                                                                     .parentBgColor
//                                                                     .withOpacity(
//                                                                         0.2),
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             6),
//                                                                 border:
//                                                                     Border.all(
//                                                                   color: AppColors
//                                                                       .parentBgColor,
//                                                                   width: 1,
//                                                                 ),
//                                                               ),
//                                                               child: Row(
//                                                                 mainAxisAlignment:
//                                                                     MainAxisAlignment
//                                                                         .center,
//                                                                 children: [
//                                                                   const Icon(
//                                                                     Icons
//                                                                         .open_in_new,
//                                                                     size: 16,
//                                                                     color: AppColors
//                                                                         .parentBgColor,
//                                                                   ),
//                                                                   6.width,
//                                                                   Text(
//                                                                     "Open Externally",
//                                                                     style: AppTextStyle
//                                                                         .smallNormalText
//                                                                         .copyWith(
//                                                                       color: AppColors
//                                                                           .parentBgColor,
//                                                                       fontSize:
//                                                                           12,
//                                                                       fontWeight:
//                                                                           FontWeight
//                                                                               .w500,
//                                                                     ),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//                                                         10.width,
//                                                         // Download button
//                                                         Expanded(
//                                                           child:
//                                                               GestureDetector(
//                                                             onTap: () =>
//                                                                 _downloadAttachment(
//                                                                     attachment
//                                                                             .url ??
//                                                                         "",
//                                                                     filename),
//                                                             child: Container(
//                                                               padding:
//                                                                   const EdgeInsets
//                                                                       .symmetric(
//                                                                       vertical:
//                                                                           8),
//                                                               decoration:
//                                                                   BoxDecoration(
//                                                                 color: Colors
//                                                                     .green
//                                                                     .withOpacity(
//                                                                         0.2),
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             6),
//                                                                 border:
//                                                                     Border.all(
//                                                                   color: Colors
//                                                                       .green,
//                                                                   width: 1,
//                                                                 ),
//                                                               ),
//                                                               child: Row(
//                                                                 mainAxisAlignment:
//                                                                     MainAxisAlignment
//                                                                         .center,
//                                                                 children: [
//                                                                   const Icon(
//                                                                     Icons
//                                                                         .download,
//                                                                     size: 16,
//                                                                     color: Colors
//                                                                         .green,
//                                                                   ),
//                                                                   6.width,
//                                                                   Text(
//                                                                     "Download",
//                                                                     style: AppTextStyle
//                                                                         .smallNormalText
//                                                                         .copyWith(
//                                                                       color: Colors
//                                                                           .green,
//                                                                       fontSize:
//                                                                           12,
//                                                                       fontWeight:
//                                                                           FontWeight
//                                                                               .w500,
//                                                                     ),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ] else ...[
//                                                     // Non-image file expanded view
//                                                     Container(
//                                                       width: double.infinity,
//                                                       padding:
//                                                           const EdgeInsets.all(
//                                                               16),
//                                                       decoration: BoxDecoration(
//                                                         color: AppColors
//                                                             .cardBackgroundColor
//                                                             .withOpacity(0.5),
//                                                         borderRadius:
//                                                             BorderRadius
//                                                                 .circular(8),
//                                                         border: Border.all(
//                                                           color: filename
//                                                               .getFileColor()
//                                                               .withOpacity(0.3),
//                                                         ),
//                                                       ),
//                                                       child: Column(
//                                                         children: [
//                                                           Icon(
//                                                             filename
//                                                                 .getFileIcon(), // Using extension method
//                                                             size: 48,
//                                                             color: filename
//                                                                 .getFileColor(), // Using extension method
//                                                           ),
//                                                           10.height,
//                                                           Text(
//                                                             "File preview not available",
//                                                             style: AppTextStyle
//                                                                 .smallNormalText
//                                                                 .copyWith(
//                                                               color: AppColors
//                                                                   .textGreyColor,
//                                                               fontSize: 14,
//                                                             ),
//                                                           ),
//                                                           6.height,
//                                                           Text(
//                                                             "${StringCasingExtension(filename.getFileCategory()).capitalizeFirst()} • ${filename.getFileExtension().toUpperCase()}",
//                                                             style: AppTextStyle
//                                                                 .smallNormalText
//                                                                 .copyWith(
//                                                               color: filename
//                                                                   .getFileColor(),
//                                                               fontSize: 12,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w500,
//                                                             ),
//                                                           ),
//                                                           15.height,
//                                                           // Open externally button for non-images
//                                                           GestureDetector(
//                                                             onTap: () =>
//                                                                 _openAttachmentExternally(
//                                                                     attachment
//                                                                             .url ??
//                                                                         ""),
//                                                             child: Container(
//                                                               padding:
//                                                                   const EdgeInsets
//                                                                       .symmetric(
//                                                                       horizontal:
//                                                                           20,
//                                                                       vertical:
//                                                                           8),
//                                                               decoration:
//                                                                   BoxDecoration(
//                                                                 color: filename
//                                                                     .getFileColor(),
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             6),
//                                                               ),
//                                                               child: Row(
//                                                                 mainAxisSize:
//                                                                     MainAxisSize
//                                                                         .min,
//                                                                 children: [
//                                                                   const Icon(
//                                                                     Icons
//                                                                         .open_in_new,
//                                                                     size: 16,
//                                                                     color: AppColors
//                                                                         .white,
//                                                                   ),
//                                                                   6.width,
//                                                                   Text(
//                                                                     "Open File",
//                                                                     style: AppTextStyle
//                                                                         .smallNormalText
//                                                                         .copyWith(
//                                                                       color: AppColors
//                                                                           .white,
//                                                                       fontSize:
//                                                                           12,
//                                                                       fontWeight:
//                                                                           FontWeight
//                                                                               .w500,
//                                                                     ),
//                                                                   ),
//                                                                 ],
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ],
//                                               ],
//                                             ),
//                                           );
//                                         }).toList(),
//                                       ),
//                                     ] else ...[
//                                       Container(
//                                         padding: const EdgeInsets.all(12),
//                                         decoration: BoxDecoration(
//                                           color: AppColors.cardBackgroundColor
//                                               .withOpacity(0.5),
//                                           borderRadius:
//                                               BorderRadius.circular(8),
//                                           border: Border.all(
//                                             color: AppColors.textGreyColor
//                                                 .withOpacity(0.3),
//                                           ),
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             const Icon(
//                                               Icons.attach_file,
//                                               size: 16,
//                                               color: AppColors.textGreyColor,
//                                             ),
//                                             8.width,
//                                             Text(
//                                               "No attachments",
//                                               style: AppTextStyle
//                                                   .smallNormalText
//                                                   .copyWith(
//                                                 color: AppColors.textGreyColor
//                                                     .withOpacity(0.7),
//                                                 fontSize: 14,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   ],
//                                 ),
//                                 20.height,

//                                 // Divider
//                                 const Divider(color: AppColors.textGreyColor),
//                                 20.height,

//                                 // Update Status Section
//                                 Text(
//                                   "Update Task Status",
//                                   style: AppTextStyle.mediumHeader.copyWith(
//                                       color: AppColors.white,
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                                 10.height,

//                                 // Status Update Dropdown
//                                 Text(
//                                   "New Status",
//                                   style: AppTextStyle.smallNormalText.copyWith(
//                                       color: AppColors.textGreyColor,
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w400),
//                                 ),
//                                 5.height,
//                                 Container(
//                                   width: double.infinity,
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 12, vertical: 4),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.cardBackgroundColor,
//                                     borderRadius: BorderRadius.circular(10),
//                                     border: Border.all(
//                                         color: AppColors.textGreyColor
//                                             .withOpacity(0.3)),
//                                   ),
//                                   child: DropdownButtonHideUnderline(
//                                     child: DropdownButton<String>(
//                                       value: _getValidDropdownValue(
//                                           _selectedStatus),
//                                       isExpanded: true,
//                                       hint: Text(
//                                         "Select Status",
//                                         style: AppTextStyle.smallNormalText
//                                             .copyWith(
//                                           color: AppColors.textGreyColor,
//                                         ),
//                                       ),
//                                       icon: const Icon(Icons.arrow_drop_down,
//                                           color: AppColors.white),
//                                       dropdownColor:
//                                           AppColors.cardBackgroundColor,
//                                       items: _getDropdownItems(),
//                                       onChanged: (String? newValue) {
//                                         setState(() {
//                                           _selectedStatus = newValue;
//                                         });
//                                         LoggerService.log(
//                                             "Selected Status: $newValue");
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                                 20.height,

//                                 // Update Message
//                                 Text(
//                                   "Update Message",
//                                   style: AppTextStyle.smallNormalText.copyWith(
//                                       color: AppColors.textGreyColor,
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w400),
//                                 ),
//                                 5.height,
//                                 TextFormField(
//                                   controller: _updateMessageController,
//                                   maxLines: 4,
//                                   cursorColor:
//                                       AppColors.parentBgColor, // Add this line
//                                   style: AppTextStyle.smallNormalText.copyWith(
//                                     color: AppColors.white,
//                                   ),
//                                   decoration: InputDecoration(
//                                     hintText:
//                                         "Add your update message here...\nDescribe what you've done or any relevant information.",
//                                     hintStyle:
//                                         AppTextStyle.smallNormalText.copyWith(
//                                       color: AppColors.textGreyColor
//                                           .withOpacity(0.7),
//                                     ),
//                                     filled: true,
//                                     fillColor: AppColors.cardBackgroundColor,
//                                     border: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                       borderSide: BorderSide(
//                                           color: AppColors.textGreyColor
//                                               .withOpacity(0.3)),
//                                     ),
//                                     enabledBorder: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                       borderSide: BorderSide(
//                                           color: AppColors.textGreyColor
//                                               .withOpacity(0.3)),
//                                     ),
//                                     focusedBorder: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                       borderSide: const BorderSide(
//                                           color: AppColors.parentBgColor),
//                                     ),
//                                   ),
//                                 ),
//                                 20.height,

//                                 // Update Button
//                                 SizedBox(
//                                   width: double.infinity,
//                                   child: PrimaryElevatedButton(
//                                     label: "Update Task",
//                                     onPressed: () {
//                                       _handleTaskUpdate(taskData);
//                                       controller.getAllTaskData();
//                                     },
//                                     iconPath: AppImages.coreArrowRight,
//                                     showIcon: true,
//                                     buttonColor: AppColors.parentBgColor,
//                                   ),
//                                 ),
//                                 30.height,
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper method to get capitalized full name
//   String _getCapitalizedFullName(dynamic person) {
//     if (person == null) return "Unknown";

//     final firstName =
//         StringCasingExtension(person.firstName ?? "").capitalizeFirst();
//     final lastName =
//         StringCasingExtension(person.lastName ?? "").capitalizeFirst();
//     final fullName = "$firstName $lastName".trim();

//     return fullName.isEmpty ? "Unknown" : fullName;
//   }

//   void _handleTaskUpdate(dynamic taskData) {
//     // Get the update message and selected status
//     String updateMessage = _updateMessageController.text.trim();
//     String currentStatus = taskData.status ?? "new";
//     String currentMappedStatus =
//         _mapApiStatusToDropdownValue(currentStatus) ?? "new";
//     String newStatus = _selectedStatus ?? currentMappedStatus;

//     // LoggerService.log the values (you can replace this with actual API call)
//     LoggerService.log("=== TASK UPDATE ===");
//     LoggerService.log("Task ID: ${widget.taskId}");
//     LoggerService.log(
//         "Task Title: ${StringCasingExtension(taskData.title ?? 'Unknown').capitalizeFirst()}");
//     LoggerService.log(
//         "Original API Status: ${taskData.status ?? 'Unknown'} -> Display: ${_getDisplayStatus(currentStatus)}");
//     LoggerService.log(
//         "Current Mapped Status: ${currentMappedStatus} -> Display: ${_getDropdownDisplayName(currentMappedStatus)}");
//     LoggerService.log(
//         "New Status: ${newStatus} -> Display: ${_getDropdownDisplayName(newStatus)}");
//     LoggerService.log(
//         "Update Message: ${updateMessage.isEmpty ? 'No message provided' : StringCasingExtension(updateMessage).capitalizeFirst()}");
//     LoggerService.log("=================");

//     // Validation
//     if (newStatus == currentMappedStatus && updateMessage.isEmpty) {
//       _showSnackBar("Please select a new status or add an update message",
//           isError: true);
//       return;
//     }

//     if (newStatus != currentMappedStatus && updateMessage.isEmpty) {
//       _showSnackBar("Please add a message describing the status change",
//           isError: true);
//       return;
//     }

//     // Show success message
//     if (newStatus != currentMappedStatus) {
//       _showSnackBar(
//           "Task status updated from '${_getDropdownDisplayName(currentMappedStatus)}' to '${_getDropdownDisplayName(newStatus)}'",
//           isError: false);
//     } else {
//       // _showSnackBar("Task update message added successfully", isError: false);
//     }

//     // Here you would typically call an API to update the task
//     // Example:
//     taskController.updateTaskStatus(
//       taskId: widget.taskId,
//       newStatus: newStatus,
//       updateMessage: updateMessage,
//     );

//     // Clear the message field after successful update
//     _updateMessageController.clear();
//   }

//   void _showSnackBar(String message, {required bool isError}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }

//   // Toggle attachment expansion
//   void _toggleAttachmentExpansion(int index) {
//     setState(() {
//       if (expandedAttachments.contains(index)) {
//         expandedAttachments.remove(index);
//       } else {
//         expandedAttachments.add(index);
//       }
//     });
//   }

//   // Open attachment externally
//   void _openAttachmentExternally(String url) {
//     if (url.isEmpty) {
//       _showSnackBar("Invalid attachment URL", isError: true);
//       return;
//     }

//     LoggerService.log("Opening attachment externally: $url");

//     // Use your existing launchWebUrl method
//     launchWebUrl(url);

//     _showSnackBar("Opening attachment externally", isError: false);
//   }

//   // Download attachment
//   void _downloadAttachment(String url, String filename) {
//     if (url.isEmpty) {
//       _showSnackBar("Invalid attachment URL", isError: true);
//       return;
//     }

//     LoggerService.log(
//         "Downloading attachment: ${StringCasingExtension(filename).capitalizeFirst()} from $url");

//     // Implement download functionality here
//     // You can use packages like dio, http, or flutter_downloader

//     // _showSnackBar("Download started: ${StringCasingExtension(filename).capitalizeFirst()}", isError: false);

//     // Example implementation:
//     // try {
//     //   // Use dio or http to download the file
//     //   // Save to device storage
//     //   _showSnackBar("Downloaded: $filename", isError: false);
//     // } catch (e) {
//     //   _showSnackBar("Download failed", isError: true);
//     // }
//   }

//   // Get status color
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'to do':
//       case 'new':
//       case 'todo':
//       case 'pending':
//       case 'open':
//         return AppColors.textGreyColor;
//       case 'in progress':
//       case 'in_progress':
//       case 'inprogress':
//       case 'progress':
//       case 'working':
//         return Colors.orange;
//       case 'review':
//       case 'in review':
//       case 'in_review':
//       case 'reviewing':
//         return Colors.blue;
//       case 'done':
//       case 'completed':
//       case 'finished':
//       case 'closed':
//       case 'complete':
//         return Colors.green;
//       case 'blocked':
//         return Colors.red;
//       default:
//         return AppColors.parentBgColor;
//     }
//   }

//   // Get priority color
//   Color _getPriorityColor(String priority) {
//     switch (priority.toLowerCase()) {
//       case 'high':
//         return Colors.red;
//       case 'medium':
//         return Colors.orange;
//       case 'low':
//         return Colors.green;
//       default:
//         return AppColors.white;
//     }
//   }

//   // Format date
//   String _formatDate(dynamic dateValue) {
//     if (dateValue == null) {
//       return "Not set";
//     }

//     try {
//       DateTime date;
//       if (dateValue is DateTime) {
//         date = dateValue;
//       } else if (dateValue is String) {
//         date = DateTime.parse(dateValue);
//       } else {
//         return "Invalid date";
//       }

//       return "${date.day}/${date.month}/${date.year}";
//     } catch (e) {
//       return "Invalid date";
//     }
//   }
// }
