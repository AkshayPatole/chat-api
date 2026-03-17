import 'dart:async';
import 'package:baap_crm_app/features/task/model/get_assigned_all_count.dart';
import 'package:baap_crm_app/features/task/model/task_statistics_model.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/logger_service.dart';
import '../model/get_all_task_model.dart';
import '../model/get_by_user_client_model.dart';
import '../model/get_task_by_id_model.dart';
import '../repo/task_repo.dart';

class TaskController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final String taskUiUpdateKey = "taskUi";
  static const String taskDataWidgetKey = 'taskDataWidgetKey';
  static const String cardUpdateWidgetKey = 'cardUpdateWidgetKey';
  static const String taskDataByIdWidgetKey = 'taskDataByIdWidgetKey';
  static const String taskTabKey = 'taskTabKey';

  // Tab controller for TabBarView
  late TabController tabController;
  int selectedTabsIndex = 0;

  // Dynamic tab types for task statuses - starts with ALL only, will be rebuilt from API stats
  List<String> _sortedTabTypes = ['ALL'];
  List<String> get sortedTabTypes => _sortedTabTypes;

  // Pagination variables
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool hasMoreData = true;
  bool isPaginationLoading = false;

  // Loading and error states
  bool isLoading = true;
  bool isTask = false;
  bool hasError = false;
  String errorMessage = '';

  // Current filter action and status
  String? currentFilterAction;
  String? currentFilterStatus;

  // ADDED: Track dropdown filter for proper UI updates
  String? currentDropdownFilter;

  // Statistics data
  TaskStatisticsModel? _taskStatistics;
  TaskStatisticsModel? get taskStatistics => _taskStatistics;

  @override
  void onInit() {
    super.onInit();
    // Initialize with 1 tab (ALL). Will rebuild once stats arrive
    tabController = TabController(length: _sortedTabTypes.length, vsync: this);
    tabController.addListener(_onTabChangeInternal);
    _initializeData();
  }

  void _initializeData() {
    Timer(const Duration(milliseconds: 500), () {
      getAllTaskData();
    });

    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([taskUiUpdateKey]);
    });
  }

  // Get task statistics from API (dynamic status list)
  Future<void> getTaskStatistics({String? filterAction}) async {
    try {
      _taskStatistics =
          await _taskRepo.getTaskStatistics(filterAction: filterAction);

      // Reset counts then rebuild from response
      taskCounts.clear();

      final statsList = _taskStatistics?.data ?? [];
      for (final item in statsList) {
        final key = _normalizeStatusKey(item.statusName);
        if (key.isEmpty) continue;
        final parsed = int.tryParse(item.count ?? '0') ?? 0;
        taskCounts[key] = parsed;
      }

      updateSortedTabTypes();
      _rebuildTabController();
      update([cardUpdateWidgetKey, taskTabKey]);
    } catch (e) {
      LoggerService.error("Error fetching task statistics: $e");
      // Keep existing counts if API fails
    }
  }

  // Normalize API status name into a key we can use for API filtering and UI mapping
  String _normalizeStatusKey(String? raw) {
    if (raw == null) return '';
    String key = raw.trim().toLowerCase();
    key = key.replaceAll('-', '_');
    key = key.replaceAll(' ', '_');
    // Known normalizations
    if (key == 'inprogress') key = 'in_progress';
    if (key == 'intesting') key = 'in_testing';
    return key;
  }

  // Update sorted tab types based on task counts - includes ALL first and sorts others by count
  void updateSortedTabTypes() {
    // Sort statuses by count desc
    final entries = taskCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    _sortedTabTypes = ['ALL', ...entries.map((e) => e.key)];
  }

  // Rebuild TabController when tab types change
  void _rebuildTabController() {
    final int previousIndex = selectedTabsIndex;

    tabController.removeListener(_onTabChangeInternal);
    tabController.dispose();

    tabController = TabController(length: _sortedTabTypes.length, vsync: this);
    tabController.addListener(_onTabChangeInternal);

    // Clamp index to valid range (avoid type issues with clamp returning num)
    int maxIndex = _sortedTabTypes.isEmpty ? 0 : _sortedTabTypes.length - 1;
    int nextIndex = previousIndex;
    if (nextIndex < 0) nextIndex = 0;
    if (nextIndex > maxIndex) nextIndex = maxIndex;

    selectedTabsIndex = nextIndex;
    tabController.index = selectedTabsIndex;
  }

  void _onTabChangeInternal() {
    if (!tabController.indexIsChanging) {
      String taskStatus = _sortedTabTypes[tabController.index];
      changeTaskTab(tabController.index, taskStatus: taskStatus);
    }
  }

  // Change task tab - dynamic mapping
  void changeTaskTab(int index, {String? taskStatus}) {
    if (selectedTabsIndex == index) {
      return;
    }
    selectedTabsIndex = index;

    final statusToUse = taskStatus ?? _sortedTabTypes[index];
    final String? apiStatus = statusToUse == 'ALL' ? null : statusToUse;

    getAllTaskData(
        action: currentFilterAction, isRefresh: true, status: apiStatus);

    update([taskTabKey]);
    update([taskDataWidgetKey]);
  }

  // Task data response
  GetAllTaskModel? _taskResponseData;
  GetAllTaskModel? get taskDataResponse => _taskResponseData;

  // Task Count data response
  GetAssignedAllCount? _assignedAllCount;
  GetAssignedAllCount? get getAssignedAllCount => _assignedAllCount;

  // User data
  GetUserByClientModel? getUserByClientModel;

  final ITaskRepo _taskRepo = TaskRepo();

  List<Task> visibleTasks = [];

  bool isShowingAssignedBy = false;
  bool isShowingAssignedTo = false;
  bool isShowingAssignedAll = false;

  // UPDATED: Main method to get all task data with dropdown filter fixes
  Future<void> getAllTaskData(
      {String? action = 'assigned_to',
      bool isRefresh = true,
      String? status}) async {
    try {
      if (isRefresh) {
        _resetPagination();
        currentFilterAction = action;
        currentFilterStatus = status;

        // ADDED: Track dropdown filter for proper UI updates
        if (action == 'assigned_by') {
          currentDropdownFilter = 'assigned_by';
        } else {
          currentDropdownFilter = 'my_tasks';
        }

        visibleTasks.clear();

        // ADDED: Call getTaskStatistics with the filter parameter when refreshing
        await getTaskStatistics(filterAction: action);
      }

      isTask = true;
      isLoading = isRefresh;
      isPaginationLoading = !isRefresh;
      hasError = false;
      errorMessage = '';

      update([taskDataWidgetKey]);

      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);
      String? userId = storage.read(LocalStorageKeyStrings.loggedInUserId);

      if (clientId == null || clientId.isEmpty) {
        throw Exception("Client ID not found in storage");
      }

      if (userId == null || userId.isEmpty) {
        throw Exception("User ID not found in storage");
      }

      // Build request data
      Map<String, dynamic> data = {
        'page': currentPage.toString(),
        'limit': pageSize.toString(),
      };

      // Only add status if it's not null (for ALL tab, status should be null)
      if (status != null && status.isNotEmpty) {
        data["status"] = status;
      }
      if (action == null || action.isEmpty || action == 'user_id') {
        data['user_id'] = userId;
      } else {
        data[action] = userId;
      }

      _taskResponseData =
          await _taskRepo.getAllTask(clientId: clientId, data: data);

      if (_taskResponseData == null) {
        hasError = true;
        errorMessage = "Failed to load tasks - API returned null";
        if (isRefresh) visibleTasks.clear();
      } else {
        final responseData = _taskResponseData?.data;

        if (responseData != null && responseData.isNotEmpty) {
          totalRecords = _taskResponseData?.pagination?.total ?? 0;

          if (isRefresh) {
            visibleTasks = List<Task>.from(responseData);
          } else {
            visibleTasks.addAll(responseData);
          }

          hasMoreData = visibleTasks.length < totalRecords;
          _updateViewStates(action);
          hasError = false;
          errorMessage = '';
        } else {
          if (isRefresh) {
            visibleTasks.clear();
          }
          hasError = false;
          errorMessage = responseData == null
              ? "No data received from server"
              : "No tasks found";
        }
      }
    } catch (e) {
      hasError = true;
      errorMessage = "Error: $e";

      if (isRefresh) {
        visibleTasks.clear();
        _taskResponseData = null;
      }
    } finally {
      isTask = false;
      isLoading = false;
      isPaginationLoading = false;

      update([taskDataWidgetKey]);
      update([cardUpdateWidgetKey]);
    }
  }

  Future<void> fetchMoreTasks(int page, int pageSize) async {
    if (isPaginationLoading || !hasMoreData) {
      return;
    }

    currentPage = page;
    this.pageSize = pageSize;
    await getAllTaskData(
        action: currentFilterAction,
        isRefresh: false,
        status: currentFilterStatus);
  }

  // UPDATED: Fixed method to properly handle view states
  void _updateViewStates(String? action) {
    isShowingAssignedBy = action == 'assigned_by';
    isShowingAssignedTo = action == 'assigned_to';
    isShowingAssignedAll = action == 'user_id' || action == null;

    // Clear conflicting states for better consistency
    if (isShowingAssignedBy) {
      isShowingAssignedTo = false;
      isShowingAssignedAll = false;
    } else if (isShowingAssignedTo) {
      isShowingAssignedBy = false;
      isShowingAssignedAll = false;
    } else if (isShowingAssignedAll) {
      isShowingAssignedBy = false;
      isShowingAssignedTo = false;
    }
  }

  void _resetPagination() {
    currentPage = 1;
    totalRecords = 0;
    hasMoreData = true;
    isPaginationLoading = false;
  }

  // Task counts - dynamic map built from API statistics
  Map<String, int> taskCounts = {};

  // Get task count by status
  int getTaskCountByStatus(String status) {
    return taskCounts[status] ?? 0;
  }

  // Clear all data
  void clearData() {
    visibleTasks.clear();
    errorMessage = '';
    hasError = false;
    isShowingAssignedBy = false;
    isShowingAssignedTo = false;
    isShowingAssignedAll = false;
    _taskResponseData = null;
    _resetPagination();
    currentFilterAction = null;
    currentFilterStatus = null;
    currentDropdownFilter = null; // ADDED: Clear dropdown filter
    update([taskDataWidgetKey]);
    update([cardUpdateWidgetKey]);
  }

  // Task data response by Id
  GetAllTaskModelById? _allTaskModelById;
  GetAllTaskModelById? get getAllTaskModelById => _allTaskModelById;

  // Get task by ID
  Future<void> getAllTaskDataById(String taskId) async {
    try {
      isTask = true;
      isLoading = true;
      hasError = false;
      errorMessage = '';
      _allTaskModelById = null; // Clear previous data
      update([taskDataByIdWidgetKey]);

      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        throw Exception("Client ID not found");
      }

      LoggerService.log("Fetching task by ID: $taskId");

      // Try up to 3 times with exponential backoff
      int retryCount = 0;
      const maxRetries = 3;

      while (retryCount < maxRetries) {
        try {
          _allTaskModelById = await _taskRepo.getTaskById(taskId);
          break; // Success, exit the retry loop
        } catch (e) {
          retryCount++;
          LoggerService.error(
              "getAllTaskDataById - Attempt $retryCount failed: $e");

          if (retryCount >= maxRetries) {
            rethrow; // Re-throw the last error
          }

          // Wait before retrying (exponential backoff)
          await Future.delayed(Duration(seconds: retryCount));
        }
      }

      LoggerService.log(
          "getAllTaskDataById - Response received: $_allTaskModelById");
      LoggerService.log(
          "getAllTaskDataById - Success: ${_allTaskModelById?.success}");
      LoggerService.log(
          "getAllTaskDataById - Message: ${_allTaskModelById?.message}");
      LoggerService.log(
          "getAllTaskDataById - Data length: ${_allTaskModelById?.data?.length}");

      if (_allTaskModelById == null) {
        hasError = true;
        errorMessage = "Failed to load task - API returned null";
        LoggerService.error(
            "getAllTaskDataById: API returned null for taskId: $taskId");
      } else if (_allTaskModelById!.success == false) {
        hasError = true;
        errorMessage = _allTaskModelById!.message ?? "Failed to load task";
        LoggerService.error(
            "getAllTaskDataById: API returned success=false for taskId: $taskId, message: ${_allTaskModelById!.message}");
      } else if (_allTaskModelById!.data == null ||
          _allTaskModelById!.data!.isEmpty) {
        hasError = true;
        errorMessage = "Task not found or no data available";
        LoggerService.error(
            "getAllTaskDataById: No data in response for taskId: $taskId");
      } else {
        hasError = false;
        errorMessage = '';
        LoggerService.log("Task data loaded successfully for taskId: $taskId");
      }
    } catch (e) {
      hasError = true;
      errorMessage = "Something went wrong. Please try after some time!";
      LoggerService.error("getAllTaskDataById error: $e");
      _allTaskModelById = null;
    } finally {
      isTask = false;
      isLoading = false;
      update([taskDataByIdWidgetKey]);
    }
  }

  Future<bool> updateTaskStatus({
    required String taskId,
    required String newStatus,
    required String updateMessage,
  }) async {
    try {
      // Reset error state before updating
      hasError = false;
      errorMessage = '';
      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);
      update([taskDataByIdWidgetKey]);

      Map<String, dynamic> taskData = {
        "status": newStatus,
        "message": [updateMessage],
        "client_id": clientId
      };

      final result = await _taskRepo.updateTask(taskId, taskData);

      if (result != null) {
        // Add a small delay to ensure the API has processed the update
        await Future.delayed(const Duration(milliseconds: 500));

        // Refresh the task data after successful update
        await getAllTaskDataById(taskId);
        ToastServices.success("Success", "Task updated successfully");
        return true;
      } else {
        hasError = true;
        errorMessage = "Failed to update task";
        ToastServices.error("Error", "Failed to update task");
        update([taskDataByIdWidgetKey]);
        return false;
      }
    } catch (e) {
      hasError = true;
      errorMessage = "Something went wrong while updating task";
      ToastServices.error("Error", "Something went wrong while updating task");
      update([taskDataByIdWidgetKey]);
      return false;
    }
  }

  // Refresh tasks
  Future<void> refreshTasks() async {
    await getAllTaskData(
        action: currentFilterAction,
        isRefresh: true,
        status: currentFilterStatus);
  }

  @override
  void onClose() {
    tabController.removeListener(_onTabChangeInternal);
    tabController.dispose();
    super.onClose();
  }
}
