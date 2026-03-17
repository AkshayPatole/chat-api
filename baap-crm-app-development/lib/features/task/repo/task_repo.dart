import 'dart:developer';

import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/features/task/model/task_statistics_model.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_all_department_model.dart';
import '../model/get_all_task_model.dart';
import '../model/get_assigned_all_count.dart';
import '../model/get_by_user_client_model.dart';
import '../model/get_task_by_id_model.dart';

// File Upload Response Models
class FileUploadResponse {
  final bool? success;
  final String? message;
  final FileUploadData? data;

  FileUploadResponse({
    this.success,
    this.message,
    this.data,
  });

  factory FileUploadResponse.fromJson(Map<String, dynamic> json) {
    return FileUploadResponse(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null ? FileUploadData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class FileUploadData {
  final String? url;
  final String? key;
  final String? filename;
  final String? mimetype;

  FileUploadData({
    this.url,
    this.key,
    this.filename,
    this.mimetype,
  });

  factory FileUploadData.fromJson(Map<String, dynamic> json) {
    return FileUploadData(
      url: json['url'],
      key: json['key'],
      filename: json['filename'],
      mimetype: json['mimetype'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'key': key,
      'filename': filename,
      'mimetype': mimetype,
    };
  }
}

abstract class ITaskRepo {
  Future<GetAllTaskModel?> getAllTask(
      {required String clientId, Map<String, dynamic>? data});
  Future<GetUserByClientModel?> getAllUserClientById(
      {required String clientId, Map<String, dynamic>? data});
  Future<GetAllDepartmentModel?> getAllDepartment(
      {required String clientId, required String value});
  Future<GetAllTaskModel?> createTask(Map<String, dynamic> taskData);
  Future<bool> updateLeaveStatus(
      {required Map<String, dynamic> data, required String clientId});
  Future<GetAllTaskModel?> updateTask(
      String taskId, Map<String, dynamic> taskData);
  Future<GetAllTaskModelById?> getTaskById(String taskId);
  Future<GetAssignedAllCount?> getAssignedAllCount();
  Future<TaskStatisticsModel?> getTaskStatistics({String? filterAction});
  Future<FileUploadResponse?> uploadTaskFile({required String filePath});
}

class TaskRepo implements ITaskRepo {
  static final _instance = TaskRepo._internal();
  TaskRepo._internal();
  factory TaskRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  String userId =
      GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
  String clientId =
      GetStorage().read(LocalStorageKeyStrings.clientId).toString();

  @override
  Future<GetAllTaskModel?> getAllTask(
      {required String clientId, Map<String, dynamic>? data}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getAllTask}$clientId/user",
          queryParameters: data);

      if (response != null) {
        return GetAllTaskModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetUserByClientModel?> getAllUserClientById({
    required String clientId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getAllClinetUser}$clientId/users",
          queryParameters: data);

      if (response != null) {
        if (response["data"] != null && response["data"] is List) {
          final model = GetUserByClientModel.fromJson(response);
          return model;
        } else {
          LoggerService.log("No user data found in response");
        }
      } else {
        LoggerService.log(" Response is null");
      }
    } catch (e, st) {
      LoggerService.log(" getAllUserClientById error: $e\n$st");
    }

    return null;
  }

  @override
  Future<GetAllDepartmentModel?> getAllDepartment(
      {required String clientId, required String value}) async {
    try {
      final response = await _service.getRequest(
        EndPoint.getAllDepartment,
        queryParameters: {"client_id": clientId, "k": value},
      );

      if (response != null) {
        return GetAllDepartmentModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetAllTaskModel?> createTask(Map<String, dynamic> taskData) async {
    try {
      final requestData = {
        ...taskData,
        'client_id': clientId,
      };

      final response = await _service.postRequest(
        EndPoint.createTask,
        body: requestData,
      );

      if (response != null) {
        return GetAllTaskModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateLeaveStatus(
      {required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.putRequest("${EndPoint.leaveApproveRejectUrl}/$clientId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<GetAllTaskModel?> updateTask(
      String taskId, Map<String, dynamic> taskData) async {
    try {
      final requestData = {
        ...taskData,
      };

      final response = await _service.putRequest(
        "${EndPoint.updateTask}/$taskId",
        body: requestData,
      );

      if (response != null) {
        return GetAllTaskModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Map<String, String> _getUserCredentials() {
    String userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();

    return {
      'userId': userId,
      'clientId': clientId,
    };
  }

  @override
  Future<GetAllTaskModelById?> getTaskById(String taskId) async {
    try {
      GetAllTaskModelById? getAllTaskModelById;
      final credentials = _getUserCredentials();

      final url = "${EndPoint.getAllTask}/${credentials['clientId']}/$taskId";
      final response = await _service.getRequest(url);

      getAllTaskModelById = GetAllTaskModelById.fromJson(response);
      return getAllTaskModelById;
    } catch (e) {
      log("Error in getTaskById: $e");
      return null;
    }
  }

  @override
  Future<GetAssignedAllCount?> getAssignedAllCount() async {
    try {
      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      final String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
      final response = await _service.getRequest(
          "${EndPoint.getTaskCount}/$clientId/user",
          queryParameters: {"user_id": userId});

      if (response != null) {
        return GetAssignedAllCount.fromJson(response);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<TaskStatisticsModel?> getTaskStatistics({String? filterAction}) async {
    try {
      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      final String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
      
      // Build query parameters
      Map<String, dynamic> queryParams = {};
      
      // Always add user_id
      if (userId != null) {
        queryParams["user_id"] = userId;
      }
      
      // Add filter parameter based on action
      if (filterAction != null && filterAction.isNotEmpty) {
        if (filterAction == 'assigned_by') {
          queryParams["assigned_by"] = userId;
        } else if (filterAction == 'assigned_to') {
          queryParams["assigned_to"] = userId;
        }
        
        // Remove user_id when using specific filter to avoid conflict
        queryParams.remove("user_id");
      }
      
      final response = await _service.getRequest(
        "${EndPoint.getTaskStatistics}/client/$clientId/user",
        queryParameters: queryParams
      );

      if (response != null) {
        return TaskStatisticsModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.error("Error fetching task statistics: $e");
      return null;
    }
  }

  @override
  Future<FileUploadResponse?> uploadTaskFile({required String filePath}) async {
    try {
      LoggerService.log("Uploading task file: $filePath");

      // Use the postFileRequest method from NetworkService
      final response = await _service.postFileRequest(
        "${EndPoint.updateTaskFile}/${clientId.toString()}/task/${DateTime.now().millisecondsSinceEpoch}/attachments",
        filePath: filePath,
        onProgress: (progress) {
          LoggerService.log(
              "Upload progress: ${(progress * 100).toStringAsFixed(1)}%");
        },
      );

      if (response != null && response is Map<String, dynamic>) {
        if (response['success'] == true && response['data'] != null) {
          final uploadResponse = FileUploadResponse.fromJson(response);
          LoggerService.log(
              "File uploaded successfully. Key: ${uploadResponse.data?.key}");
          return uploadResponse;
        } else {
          LoggerService.error(
              "Upload failed: ${response['message'] ?? 'Unknown error'}");
          return null;
        }
      } else {
        LoggerService.error("Invalid response format from upload API");
        return null;
      }
    } catch (e) {
      LoggerService.error("Failed to upload task file: $e");
      return null;
    }
  }
}
