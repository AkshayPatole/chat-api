import 'dart:developer';
import 'dart:io';
import 'package:baap_crm_app/features/bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import 'package:path/path.dart' as path;

import '../../../utils/networks/toast_services/toast_services.dart';
import 'package:go_router/go_router.dart';
import '../model/get_all_department_model.dart';
import '../model/get_by_user_client_model.dart';
import '../repo/task_repo.dart';
import 'task_controller.dart';

// Custom Field class
class CustomField {
  final String title;
  final String description;
  
  CustomField({required this.title, required this.description});
  
  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
  };
  
  factory CustomField.fromJson(Map<String, dynamic> json) => CustomField(
    title: json['title'] ?? '',
    description: json['description'] ?? '',
  );
}

class TaskCreateController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final BottomNavBarController bottomNavBarController =
      Get.find<BottomNavBarController>();
  final ITaskRepo _taskRepo = TaskRepo();

  // Keys for GetBuilder
  String taskTypeKey = "taskType";
  String statusKey = 'statusState';
  String projectStateKey = "projectState";
  String milestoneSprintKey = "milestoneSprint";
  String tagsStateKey = "tagsKey";
  String nameKey = "nameKey";
  String emailKey = "emailKey";
  String parentTaskKey = "parentTask";
  String assigneeSection = "assigneeSection";
  String departmentSection = "departmentSection";
  String dateSection = "dateSection";
  String attachmentsStateKey = "attachmentsState";
  String customFieldsStateKey = "customFieldsKey";

  // Text Controllers
  final taskTitleController = TextEditingController();
  final taskDetailsController = TextEditingController();
  final tagController = TextEditingController();
  final startDateController = TextEditingController();
  final dueDateController = TextEditingController();
  final customFieldTitleController = TextEditingController();
  final customFieldDescriptionController = TextEditingController();

  // Loading states
  bool isCreatingTask = false;
  bool isLoadingUsers = false;
  bool isLoadingDepartments = false;
  bool isUploadingFiles = false;
  int uploadingFileIndex = -1;

  // Custom Fields expansion state
  bool _isCustomFieldsExpanded = false;
  bool get isCustomFieldsExpanded => _isCustomFieldsExpanded;

  // File management
  final ImagePicker _picker = ImagePicker();
  List<File> selectedFiles = [];
  Map<String, String> uploadedFiles = {}; // filename -> url mapping

  // Data models
  GetUserByClientModel? getUserByClientModel;
  GetAllDepartmentModel? getAllDepartmentModel;

  // Dropdown Options
  List<String> priorityOptions = ['low', 'medium', 'high', 'critical'];

  // Dynamic options from API
  List<String> assigneeOptions = [];
  List<String> assigneeIds = [];
  List<String> departmentOptions = [];
  List<String> departmentIds = [];

  // Tags management
  List<String> selectedTags = [];

  // Custom Fields management
  List<CustomField> selectedCustomFields = [];

  // Date management
  DateTime? selectedStartDate;
  DateTime? selectedDueDate;

  // Selected values
  String taskTypeValue = '';
  String statusValues = '';
  String projectValues = '';
  String milestoneSprintValues = '';
  String tagsValues = '';
  String emailNameValues = '';
  String nameValues = '';
  String parentTaskValues = '';
  String selectedPriority = '';
  String selectedAssignee = '';
  String selectedAssigneeId = '';
  String selectedDepartment = '';
  String selectedDepartmentId = '';

  bool isAssigneeCustomInput = false;
  String customAssigneeValue = '';

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await getAllUsers();
    await getAllDepartments();
  }

  // Custom Fields expansion methods
  void toggleCustomFieldsExpansion() {
    _isCustomFieldsExpanded = !_isCustomFieldsExpanded;
    update([customFieldsStateKey]);
  }

  void expandCustomFields() {
    _isCustomFieldsExpanded = true;
    update([customFieldsStateKey]);
  }

  void collapseCustomFields() {
    _isCustomFieldsExpanded = false;
    update([customFieldsStateKey]);
  }

  // Add custom field method
  void addCustomField() {
    String title = customFieldTitleController.text.trim();
    String description = customFieldDescriptionController.text.trim();
    
    if (title.isEmpty) {
      ToastServices.error("Error", "Please enter field title");
      return;
    }
    
    if (description.isEmpty) {
      ToastServices.error("Error", "Please enter field description");
      return;
    }
    
    // Check if field with same title already exists
    bool titleExists = selectedCustomFields.any((field) => 
      field.title.toLowerCase() == title.toLowerCase());
    
    if (titleExists) {
      ToastServices.error("Error", "A field with this title already exists");
      return;
    }
    
    // Add new custom field
    CustomField newField = CustomField(
      title: title,
      description: description,
    );
    
    selectedCustomFields.add(newField);
    
    // Clear input fields
    customFieldTitleController.clear();
    customFieldDescriptionController.clear();
    
    // Auto-expand custom fields section when a field is added
    if (!_isCustomFieldsExpanded) {
      _isCustomFieldsExpanded = true;
    }
    
    update([customFieldsStateKey]);
    
    log("Custom field added: $title - $description");
  }

  // Remove custom field method
  void removeCustomField(int index) {
    if (index >= 0 && index < selectedCustomFields.length) {
      String removedTitle = selectedCustomFields[index].title;
      selectedCustomFields.removeAt(index);
      
      update([customFieldsStateKey]);
      
      log("Custom field removed: $removedTitle");
    }
  }

  // Clear all custom fields method
  void clearAllCustomFields() {
    selectedCustomFields.clear();
    customFieldTitleController.clear();
    customFieldDescriptionController.clear();
    
    update([customFieldsStateKey]);
    
    log("All custom fields cleared");
  }

  // Get custom fields payload for API
  List<Map<String, dynamic>> getCustomFieldsPayload() {
    log("Preparing custom fields payload: ${selectedCustomFields.length} fields");
    
    List<Map<String, dynamic>> payload = selectedCustomFields.map((field) => {
      'title': field.title.trim(),
      'description': field.description.trim(),
    }).toList();
    
    log("Custom fields payload: $payload");
    return payload;
  }

  // Helper method to check if input looks like email or mobile number
  bool _isEmailOrMobile(String input) {
    if (input.trim().isEmpty) return false;

    // Simple email pattern
    bool isEmail = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(input);

    // Simple mobile pattern (supports various formats)
    bool isMobile = RegExp(r'^[+]?[\d\s\-\(\)]{10,15}$')
        .hasMatch(input.replaceAll(' ', ''));

    return isEmail || isMobile;
  }

  // Getter for current selected assignee (for searchable dropdown)
  String? get currentSelectedAssignee {
    if (isAssigneeCustomInput && customAssigneeValue.isNotEmpty) {
      return customAssigneeValue;
    }
    return selectedAssignee.isNotEmpty ? selectedAssignee : null;
  }

  // Getter for current selected department (for searchable dropdown)
  String? get currentSelectedDepartment {
    return selectedDepartment.isNotEmpty ? selectedDepartment : null;
  }

  // File selection methods
  Future<void> pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        for (XFile image in images) {
          File file = File(image.path);
          if (!selectedFiles.any((f) => f.path == file.path)) {
            selectedFiles.add(file);
          }
        }
        update([attachmentsStateKey]);
        log("Selected ${images.length} image(s). Total files: ${selectedFiles.length}");
      }
    } catch (e) {
      log("Error picking images: $e");
      ToastServices.error("Error", "Failed to pick images: $e");
    }
  }

  Future<void> pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'txt',
          'xls',
          'xlsx',
          'ppt',
          'pptx'
        ],
      );

      if (result != null && result.files.isNotEmpty) {
        for (PlatformFile platformFile in result.files) {
          if (platformFile.path != null) {
            File file = File(platformFile.path!);
            if (!selectedFiles.any((f) => f.path == file.path)) {
              selectedFiles.add(file);
            }
          }
        }
        update([attachmentsStateKey]);
        log("Selected ${result.files.length} file(s). Total files: ${selectedFiles.length}");
      }
    } catch (e) {
      log("Error picking files: $e");
      ToastServices.error("Error", "Failed to pick files: $e");
    }
  }

  void removeFile(int index) {
    if (index >= 0 && index < selectedFiles.length) {
      String fileName = selectedFiles[index].path.split('/').last;
      selectedFiles.removeAt(index);
      uploadedFiles.remove(fileName);
      update([attachmentsStateKey]);
      log("Removed file at index $index. Remaining files: ${selectedFiles.length}");
    }
  }

  void clearAllFiles() {
    selectedFiles.clear();
    uploadedFiles.clear();
    update([attachmentsStateKey]);
    log("Cleared all files");
  }

  Future<bool> uploadAllFiles() async {
    if (selectedFiles.isEmpty) {
      log("No files to upload");
      return true;
    }

    try {
      isUploadingFiles = true;
      update([attachmentsStateKey]);

      for (int i = 0; i < selectedFiles.length; i++) {
        uploadingFileIndex = i;
        update([attachmentsStateKey]);

        File file = selectedFiles[i];
        String fileName = path.basename(file.path);

        // Check if file is already uploaded
        if (uploadedFiles.containsKey(fileName)) {
          log("File $fileName already uploaded, skipping");
          continue;
        }

        bool uploadSuccess = await uploadSingleFile(file);

        if (!uploadSuccess) {
          log("Failed to upload file: $fileName");
          ToastServices.error("Error", "Failed to upload file: $fileName");
          return false;
        }

        // Small delay between uploads
        await Future.delayed(const Duration(milliseconds: 500));
      }

      log("All files uploaded successfully. Uploaded ${uploadedFiles.length} files");
      return true;
    } catch (e) {
      log("Error uploading files: $e");
      ToastServices.error("Error", "Failed to upload files: $e");
      return false;
    } finally {
      isUploadingFiles = false;
      uploadingFileIndex = -1;
      update([attachmentsStateKey]);
    }
  }

  Future<bool> uploadSingleFile(File file) async {
    try {
      String fileName = path.basename(file.path);
      log("Uploading file: $fileName");

      // Use the new upload API method
      final uploadResponse =
          await _taskRepo.uploadTaskFile(filePath: file.path);

      if (uploadResponse != null &&
          uploadResponse.success == true &&
          uploadResponse.data != null) {
        final fileData = uploadResponse.data!;

        if (fileData.key != null && fileData.key!.isNotEmpty) {
          uploadedFiles[fileName] = fileData.key!; // Store the key, not the URL
          log("Successfully uploaded $fileName. Key: ${fileData.key}");
          return true;
        } else {
          log("Failed to get file key for: $fileName");
          return false;
        }
      } else {
        log("Failed to upload file: $fileName - ${uploadResponse?.message ?? 'Unknown error'}");
        return false;
      }
    } catch (e) {
      log("Error uploading single file: $e");
      return false;
    }
  }

  // Create attachments payload - CORRECTED VERSION
  List<Map<String, String>> getAttachmentsPayload() {
    List<Map<String, String>> attachments = [];

    for (String fileName in uploadedFiles.keys) {
      String? key = uploadedFiles[fileName];
      if (key != null && key.isNotEmpty) {
        attachments.add({
          'filename': fileName,
          'key': key,
        });
      }
    }

    log("Generated attachments payload: $attachments");
    return attachments;
  }

  // Date selection methods
  void selectStartDate(DateTime date) {
    selectedStartDate = date;
    startDateController.text = "${date.day}/${date.month}/${date.year}";
    update([dateSection]);
    log("Selected start date: $date");
  }

  void selectDueDate(DateTime date) {
    selectedDueDate = date;
    dueDateController.text = "${date.day}/${date.month}/${date.year}";
    update([dateSection]);
    log("Selected due date: $date");
  }

  // Tags management methods
  void addTag() {
    String newTag = tagController.text.trim();
    if (newTag.isNotEmpty && !selectedTags.contains(newTag)) {
      selectedTags.add(newTag);
      tagController.clear();
      update([tagsStateKey]);
      log("Added tag: $newTag. Total tags: ${selectedTags.length}");
    } else if (selectedTags.contains(newTag)) {
      ToastServices.error("Error", "Tag already exists");
    } else {
      ToastServices.error("Error", "Please enter a tag");
    }
  }

  void removeTag(String tag) {
    selectedTags.remove(tag);
    update([tagsStateKey]);
    log("Removed tag: $tag. Remaining tags: ${selectedTags.length}");
  }

  void clearAllTags() {
    selectedTags.clear();
    tagController.clear();
    update([tagsStateKey]);
    log("Cleared all tags");
  }

  // Get all users for assignee dropdown
  Future<void> getAllUsers({String? value}) async {
    try {
      isLoadingUsers = true;
      update([assigneeSection]);

      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error(
            "Error", "Client session not found. Please login again.");
        return;
      }

      // Handle the data map with if-else condition
      Map<String, dynamic> data;
      if (value != null && value.trim().isNotEmpty) {
        data = {"k": value.trim()};
      } else {
        data = {}; // or data = {"k": ""}; depending on your API requirements
      }

      final result = await _taskRepo.getAllUserClientById(
          clientId: clientId.toString(), data: data);

      if (result != null && result.data != null && result.data!.isNotEmpty) {
        assigneeOptions.clear();
        assigneeIds.clear();

        getUserByClientModel = result;

        for (var user in result.data!) {
          final firstName = user.firstName?.trim() ?? "";
          final lastName = user.lastName?.trim() ?? "";
          final fullName = "$firstName $lastName".trim();

          if (fullName.isNotEmpty && user.id != null) {
            assigneeOptions.add(fullName);
            assigneeIds.add(user.id!);
          }
        }

        log("Loaded ${assigneeOptions.length} users for assignment");
      } else {
        assigneeOptions.clear();
        assigneeIds.clear();
        log("No users found for search term: ${value ?? 'empty'}");
      }
    } catch (e) {
      log("Error loading assignees: $e");
      ToastServices.error("Error", "Failed to load assignees");
      assigneeOptions.clear();
      assigneeIds.clear();
    } finally {
      isLoadingUsers = false;
      update([assigneeSection]);
    }
  }

  // Get all departments for department dropdown
  Future<void> getAllDepartments({String? value}) async {
    try {
      isLoadingDepartments = true;
      update([departmentSection]);

      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error(
            "Error", "Client session not found. Please login again.");
        return;
      }

      getAllDepartmentModel = await _taskRepo.getAllDepartment(
          clientId: clientId.toString(), value: value.toString());

      departmentOptions.clear();
      departmentIds.clear();

      if (getAllDepartmentModel != null &&
          getAllDepartmentModel?.departments != null) {
        for (var department in getAllDepartmentModel!.departments!) {
          String departmentName = department.name ?? "--";
          String trimmedName = departmentName.trim();

          if (trimmedName.isNotEmpty && department.id != null) {
            departmentOptions.add(trimmedName);
            departmentIds.add(department.id!);
            log("Added department: $trimmedName with ID: ${department.id}");
          }
        }
        log("Found ${departmentOptions.length} departments");
      } else {
        log("No department data received");
        ToastServices.error("Error", "No departments found");
      }
    } catch (e) {
      log("Error getting departments: $e");
      ToastServices.error("Error", "Failed to load departments");
    } finally {
      isLoadingDepartments = false;
      update([departmentSection]);
    }
  }

  // Selection methods
  void selectTaskType(String value) {
    taskTypeValue = value;
    update([taskTypeKey]);
  }

  // Updated selectEmailName method to handle both users and custom email/mobile
  void selectEmailName(String emailValue) {
    emailNameValues = emailValue;

    // Check if this is a custom email/mobile input
    if (_isEmailOrMobile(emailValue)) {
      // This is a custom email or mobile number
      isAssigneeCustomInput = true;
      customAssigneeValue = emailValue;
      selectedAssignee = emailValue;
      selectedAssigneeId = ''; // Clear the user ID since this is custom input
      log("Selected custom assignee (email/mobile): $emailValue");
    } else {
      // This is a regular user selection
      isAssigneeCustomInput = false;
      customAssigneeValue = '';
      selectedAssignee = emailValue;

      // Find the corresponding user ID
      int index = assigneeOptions.indexOf(emailValue);
      if (index != -1 && index < assigneeIds.length) {
        selectedAssigneeId = assigneeIds[index];
        log("Selected user assignee: $selectedAssignee with ID: $selectedAssigneeId");
      } else {
        selectedAssigneeId = '';
        log("Warning: Could not find ID for assignee: $emailValue");
      }
    }

    update([emailKey]);
    update(
        [assigneeSection]); // Update assignee section for searchable dropdown
  }

  void selectDepartment(String departmentName) {
    selectedDepartment = departmentName;
    int index = departmentOptions.indexOf(departmentName);
    if (index != -1 && index < departmentIds.length) {
      selectedDepartmentId = departmentIds[index];
      log("Selected department: $selectedDepartment with ID: $selectedDepartmentId");
    }
    update([departmentSection]);
  }

  void selectPriority(String priority) {
    selectedPriority = priority;
    update();
  }

  // Reset assignee selection
  void resetAssigneeSelection() {
    selectedAssignee = '';
    selectedAssigneeId = '';
    emailNameValues = '';
    isAssigneeCustomInput = false;
    customAssigneeValue = '';
    update([assigneeSection]);
    update([emailKey]);
    log("Reset assignee selection");
  }

  // Reset department selection
  void resetDepartmentSelection() {
    selectedDepartment = '';
    selectedDepartmentId = '';
    update([departmentSection]);
    log("Reset department selection");
  }

  // Updated validation method to handle custom assignee
  bool validateTaskForm() {
    if (taskTitleController.text.trim().isEmpty) {
      ToastServices.error("Error", "Please enter task title");
      return false;
    }

    if (taskDetailsController.text.trim().isEmpty) {
      ToastServices.error("Error", "Please enter task description");
      return false;
    }

    if (selectedPriority.isEmpty) {
      ToastServices.error("Error", "Please select priority");
      return false;
    }

    // Updated assignee validation to handle custom input
    if (selectedAssignee.isEmpty) {
      ToastServices.error(
          "Error", "Please select an assignee or enter email/mobile");
      return false;
    }

    // Additional validation for custom assignee input
    if (isAssigneeCustomInput && !_isEmailOrMobile(customAssigneeValue)) {
      ToastServices.error(
          "Error", "Please enter a valid email address or mobile number");
      return false;
    }

    // For regular user selection, ensure we have a valid user ID
    if (!isAssigneeCustomInput && selectedAssigneeId.isEmpty) {
      ToastServices.error("Error", "Please select a valid team member");
      return false;
    }

    if (selectedStartDate == null) {
      ToastServices.error("Error", "Please select start date");
      return false;
    }

    if (selectedDueDate == null) {
      ToastServices.error("Error", "Please select due date");
      return false;
    }

    if (selectedDueDate!.isBefore(selectedStartDate!)) {
      ToastServices.error("Error", "Due date cannot be before start date");
      return false;
    }

    return true;
  }

  // Updated create task method to handle both user ID and custom email/mobile and custom fields
  Future<void> createTask() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (!validateTaskForm()) {
      return;
    }

    try {
      isCreatingTask = true;
      update();

      // Upload files first if any
      if (selectedFiles.isNotEmpty) {
        log("Uploading ${selectedFiles.length} files before creating task...");
        bool uploadSuccess = await uploadAllFiles();

        if (!uploadSuccess) {
          ToastServices.error(
              "Error", "Failed to upload files. Task creation aborted.");
          return;
        }
      }

      final storage = GetStorage();
      String? userId = storage.read(LocalStorageKeyStrings.loggedInUserId);
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (userId == null ||
          clientId == null ||
          userId.isEmpty ||
          clientId.isEmpty) {
        ToastServices.error(
            "Error", "User session not found. Please login again.");
        return;
      }

      // Prepare custom fields payload
      List<Map<String, dynamic>> customFieldsPayload = getCustomFieldsPayload();
      
      // Log the custom fields being sent
      log("Custom fields being sent to API: $customFieldsPayload");
      log("Number of custom fields: ${customFieldsPayload.length}");

      // Prepare task data with updated assignee handling and custom fields
      Map<String, dynamic> taskData = {
        'title': taskTitleController.text.trim(),
        'task_details': taskDetailsController.text.trim(),
        'assigned_by': userId,
        'start_date': selectedStartDate!.toIso8601String(),
        'due_date': selectedDueDate!.toIso8601String(),
        'status': 'new',
        'priority': selectedPriority,
        'department_id':
            selectedDepartmentId.isNotEmpty ? selectedDepartmentId : null,
        'tags': selectedTags,
        'attachments': getAttachmentsPayload(),
        'custom_field': customFieldsPayload, // Add custom fields to payload
        'client_id': clientId,
        'created_by': userId,
        'updated_by': userId,
      };

      if (isAssigneeCustomInput) {
        taskData['assign_to_external'] = customAssigneeValue;
        log("Using external assignee: $customAssigneeValue");
      } else {
        taskData['assigned_to'] = selectedAssigneeId;
        log("Using internal user ID for assignee: $selectedAssigneeId");
      }

      log("Creating task with data: $taskData");
      showLoadingDialog();

      final result = await _taskRepo.createTask(taskData);

      if (result != null && result.success == true) {
        ToastServices.success("Success", "Task created successfully!");
        
        // Log success details
        if (result.data != null && result.data!.isNotEmpty) {
          final createdTask = result.data!.first;
          log("Created task custom fields: ${createdTask.customField}");
        }
        
        clearForm();

        // Navigate back to dashboard
        bottomNavBarController.updateBottomNavIndex(2);
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.taskScreen);

        // Refresh task data in other controllers if they exist
        if (Get.isRegistered<TaskController>()) {
          Get.find<TaskController>().getAllTaskData();
        }
      } else {
        log("Task creation failed: ${result?.message}");
        ToastServices.error(
            "Error", result?.message ?? "Failed to create task");
      }
    } catch (e) {
      log("Error creating task: $e");
      ToastServices.error("Error", "Failed to create task: $e");
    } finally {
      hideLoadingDialog();
      isCreatingTask = false;
      update();
    }
  }

  // Updated clear form method to include new properties
  void clearForm() {
    taskTitleController.clear();
    taskDetailsController.clear();
    tagController.clear();
    startDateController.clear();
    dueDateController.clear();
    customFieldTitleController.clear();
    customFieldDescriptionController.clear();

    taskTypeValue = '';
    statusValues = '';
    projectValues = '';
    milestoneSprintValues = '';
    tagsValues = '';
    emailNameValues = '';
    nameValues = '';
    parentTaskValues = '';
    selectedPriority = '';
    selectedAssignee = '';
    selectedAssigneeId = '';
    selectedDepartment = '';
    selectedDepartmentId = '';

    // Clear custom assignee properties
    isAssigneeCustomInput = false;
    customAssigneeValue = '';

    // Clear dates, tags, files, and custom fields
    selectedStartDate = null;
    selectedDueDate = null;
    selectedTags.clear();
    selectedFiles.clear();
    uploadedFiles.clear();
    selectedCustomFields.clear();

    // Reset expansion states
    _isCustomFieldsExpanded = false;

    update();
    log("Form cleared successfully");
  }

  // Refresh data methods
  Future<void> refreshAssignees() async {
    log("Refreshing assignees...");
    await getAllUsers();
  }

  Future<void> refreshDepartments() async {
    log("Refreshing departments...");
    await getAllDepartments();
  }

  Future<void> refreshAllData() async {
    log("Refreshing all data...");
    await Future.wait([
      getAllUsers(),
      getAllDepartments(),
    ]);
  }

  // Updated print form values method
  void printFormValues() {
    log("=== TASK CREATION FORM VALUES ===");
    log("Title: ${taskTitleController.text.trim()}");
    log("Details: ${taskDetailsController.text.trim()}");
    log("Priority: $selectedPriority");

    if (isAssigneeCustomInput) {
      log("Assignee (Custom): $customAssigneeValue");
      log("Assignee Type: ${_isEmailOrMobile(customAssigneeValue) ? (_isEmail(customAssigneeValue) ? 'Email' : 'Mobile') : 'Unknown'}");
    } else {
      log("Assignee (User): $selectedAssignee (ID: $selectedAssigneeId)");
    }

    log("Department: $selectedDepartment (ID: $selectedDepartmentId)");
    log("Start Date: $selectedStartDate");
    log("Due Date: $selectedDueDate");
    log("Tags: $selectedTags");
    log("Custom Fields: ${selectedCustomFields.length} fields");
    log("Files: ${selectedFiles.length} files selected");
    log("Uploaded Files: ${uploadedFiles.length} files uploaded");
    log("================================");

    createTask();
  }

  // Helper method to check if input is specifically email
  bool _isEmail(String input) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(input);
  }

  @override
  void onClose() {
    taskTitleController.dispose();
    taskDetailsController.dispose();
    tagController.dispose();
    startDateController.dispose();
    dueDateController.dispose();
    customFieldTitleController.dispose();
    customFieldDescriptionController.dispose();
    super.onClose();
  }
}