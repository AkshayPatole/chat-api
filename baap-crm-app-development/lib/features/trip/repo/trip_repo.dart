// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';

import 'package:http/http.dart' as http;
class TripRepo {
  static final _instance = TripRepo._internal();
  TripRepo._internal();
  factory TripRepo() {
    return _instance;
  }

  final NetworkService _service = getIt();

  Future<String> startTrip({required Map<String, dynamic> payload}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.startTripUrl, body: payload);

      if (response != null &&
          response['message'] == "CRM member trip created successfully" &&
          response['data'] != null) {
        final tripId = response['data']['trip_id']?.toString() ?? '';
        if (tripId.isNotEmpty) {
          // Store the trip ID in local storage
          GetStorage().write(LocalStorageKeyStrings.activeTripId, tripId);
          return tripId;
        }
      }
      return '';
    } catch (e) {
      LoggerService.log('Error starting trip: $e');
      return '';
    }
  }

  // Update trip location
  Future<bool> updateTrip({required Map<String, dynamic> payload}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.updateTripUrl, body: payload);
      if (response != null &&
          response['message'] == "CRM member trip created successfully" &&
          response['data'] != null) {
        final tripId = response['data']['trip_id']?.toString() ?? '';
        if (tripId.isNotEmpty) {
          // Store the trip ID in local storage
          GetStorage().write(LocalStorageKeyStrings.activeTripId, tripId);
          return true;
        }
      }

      return false;
    } catch (e) {
      LoggerService.log('Error updating trip: $e');
      return false;
    }
  }

  // Stop/Complete trip
  Future<bool> stopTrip({required Map<String, dynamic> payload}) async {
    try {
      final response =
          await _service.postRequest(EndPoint.startTripUrl, body: payload);

      if (response != null &&
          response['message'] == "CRM member trip created successfully" &&
          response['data'] != null) {
        final tripId = response['data']['trip_id']?.toString() ?? '';
        if (tripId.isNotEmpty) {
          return true;
        }
      }
      return false;
    } catch (e) {
      LoggerService.log('Error stopping trip: $e');
      return false;
    }
  }

  // Get trip details - Updated to handle the correct API response structure
  Future<Map<String, dynamic>?> getTripDetails(String tripId) async {
    String clientId = GetStorage()
        .read(LocalStorageKeyStrings.clientId)
        ?.toString() ?? '';
    
    if (clientId.isEmpty) {
      LoggerService.log('Client ID not found in storage');
      return null;
    }

    try {
      // Construct the API endpoint URL
      final url = '${EndPoint.getTripDetails}$clientId/trip/$tripId';
      LoggerService.log('Calling API: $url');

      final response = await _service.getRequest(url);
      
      LoggerService.log('Trip details API response: $response');

      // Check if response is successful
      if (response != null) {
        // The API response structure according to your model is:
        // {
        //   "message": "Trip details fetched successfully",
        //   "trips": { ... trip data ... }
        // }
        
        // Check if the response contains trip data
        if (response['trips'] != null) {
          return response; // Return the entire response
        } else if (response['message'] != null) {
          // Handle case where message exists but no trip data
          LoggerService.log('API message: ${response['message']}');
          return response;
        }
      }
      
      LoggerService.log('No valid trip data found in response');
      return null;
    } catch (e) {
      LoggerService.log('Error getting trip details: $e');
      return null;
    }
  }
  Future<bool> sendBatchLocationUpdate({required List<Map<String, dynamic>> payload}) async {
  try {
    LoggerService.log("Sending batch location update with ${payload.length} locations");
    
    // API endpoint - तुमच्या existing endpoint वर base करा
    final String apiUrl = "https://${EndPoint.appBaseUrl}/auth/api/crm-member/location-logs";
    
    // Headers
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${GetStorage().read(LocalStorageKeyStrings.accessToken)}',
    };
    
    // Request body - payload हे already array format मध्ये आहे
    final requestBody = json.encode(payload);
    
    LoggerService.log("Batch API Request: $requestBody");
    
    // HTTP POST request
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: headers,
      body: requestBody,
    );
    
    LoggerService.log("Batch API Response Status: ${response.statusCode}");
    LoggerService.log("Batch API Response Body: ${response.body}");
    
    if (response.statusCode == 200) {
      // Success
      return true;
    } else {
      // Error
      LoggerService.log("Batch API Error: ${response.statusCode} - ${response.body}");
      return false;
    }
    
  } catch (e) {
    LoggerService.log("Exception in sendBatchLocationUpdate: $e");
    return false;
  }
}

}