import '../../environment_config/environment_config.dart';

class EndPoint {
  // static const String baseUrl = 'ssp-dev.simplifysandbox.net';
  static var appBaseUrl =
      EnvironmentConfiguration.baseUrlApi!; //'v4-dev.simplifysandbox.net';
  static var reportBaseUrlApi = EnvironmentConfiguration.reportBaseUrlApi!;
  static const int appId = 3498234289032;
  static const String loginUrl = '/auth/v1/api/user/login';
  static const String getAllShiftUrl = '/teai/worker/shifts';
  static const String createLead = "/auth/api/leads";
  static const String getStatus = '/auth/api/status';
  static const String groupUrl = '/auth/api/clients';
  static const String authUrl = '/auth/api/auth/login';
  static const String profileTagUrl = '/auth/api/crm-tags';
  static const String profileClientTagUrl = "/auth/api/crm-tags/client";
  static const String sourceUrL = "/auth/api/sources";
  static const String getAllUsersUrl = "/auth/api/users/client";
  static const String createMember = "/auth/api/crm-members/";
  static const String getAllCrmMember = '/auth/api/crm-members/client';
  static const String statusClientUrl = '/auth/api/status/client';
  static const String leadUrl = '/auth/api/leads/client';
  static const String getSourceUrl = "/auth/api/sources/client/";
  static const String getLeadDetailsUrl = "/auth/api/leads/client";
  static const String getLogsItemUrl = "/auth/api/leads/client";
  static const String updateLeadUrl = "/auth/api/leads/";
  static const String checkBulkLeadUrl = "/leads/exists";
  static const String checkCrmMember = "/check/member";
  static const String getCrmMember = "/crm_member";
  static const String leadUpdateUrl = "/lead";
  static const String createBulkLead = '/auth/api/leads/lead/bulk';
  static const String callSetttingUrl = '/auth/api/crm-call-setting';
  static const String getNotificationSettingUrl =
      '/auth/api/notification-credentials/client/';
  static const String createCampignUrl = "/auth/api/campaign";
  static const String getAllCampaign = 'auth/api/campaign/client';
  static const String getAllTask = '/auth/api/task/client/';
  static const String getAllClinetUser = '/auth/api/users/client/';
  static const String getAllDepartment = '/auth/api/departments/';
  static const String getTaskCount = "/auth/api/task/task_statistics/client/";
  static const String updateTask = '/auth/api/task';
  static const String createTask = '/auth/api/task';
  static const String updateTaskFile = '/auth/api/task/client/';
  static const String leaveApproveRejectUrl =
      '/auth/api/leave-management/status';
  static const String createNote = 'auth/api/lead-notes/client';
  static const String getAllCampaignCount = 'auth/api/campaign/client';
  static const String getAllNotes = 'auth/api/lead-notes/client';
  static const String sendWhatsappMessage = '/auth/api/lead-action/client';
  static const String clickToCallUrl = "/auth/api/leads/client";
  static const String createActionUrl = "/auth/api/lead-action/client";
  static const String getAllCallAgents = "/auth/api/click-to-call/agents";
  static const String getTodayInAction = '/auth/api/lead-action/client/';
  static const String createLeadLog = '/auth/api/leads/client/';
  static const String profileUserUrl = '/auth/api/users/';
  static const String clickToWhatsappMessageUrl = "/auth/api/message/client";
  static const String getCampaginWithIdUrl = '/auth/api/campaign/client/';
  static const String updatedNote = '/auth/api/lead-notes/client';
  static const String getAllAction = '/auth/api/lead-action/client/';
  static const String startTripUrl = '/auth/api/crm-member/trip';
  static const String updateTripUrl = '/auth/api/crm-member/location-logs';
  static const String triplogsUrl = '/auth/api/crm-member/location-logs/trip/';
  static const String defaultActionUrl = "/default-actions";
  static const String getTripStatisticCount =
      "/auth/api/crm-member/trip/client";
  static const String getRecentTrip = "/auth/api/crm-member/trip/client";
  static const String getTripLeads = "/auth/api/leads/client";
  static const String getTripConfiguration = "/auth/api/configuration/client";
  static const String getLeadHistory = "auth/api/leads/client/";
  static const String saveFirebaseToken = "/auth/api/firebase-tokens";
  static const String getTripDetails = "auth/api/crm-member/trip/client/";
  static const String sendOtpUrl = "auth/api/auth/request-otp";
  static const String verifyOtpUrl = "/auth/api/auth/verify-otp";
  static const String clientDetails = "/auth/api/clients";
  static const String notificationTemplateUrl =
      "/auth/api/notification-template/client";
  static const String notificationTemplateEndUrl = "/notification/template";
  static const String refreshToken = "/auth/api/auth/refresh-token";

  static const String leadCount = "/api/crm-leads/count";
  static const String leadData = "/api/crm-leads/data";
  static const String agentsCount = "/api/crm-agents/status-count";
  static const String agentsData = "/api/crm-agents/data";

  static const String logoutUrl = "/auth/api/auth/logout";
  static const String refreshTokenUrl = '/auth/api/auth/refresh-token';
  static const String getDeviceUrl = '/auth/api/clients/';
  static const String getUserRolePermission = '/auth/api/permissions/client/';
  static const String getProductUrl = "/auth/api/product/client";
  static const String getAppointmentsByUserurl =
      '/auth/api/appointment/client/';
  static const String getappointmentcount =
      '/auth/api/appointment/appointments/count/client';
  static const String getAvailabilityUrl =
      '/auth/api/user-availability/client/';
  static const String bookAppoinment = '/auth/api/appointment';
  static const String getTaskStatistics = "/auth/api/task/task_statistics";
  static const String cartCreate = "/auth/api/cart/client/";
  static const String paymentLink = "/auth/api/crm-members/";
  static const String getAllCart = "/auth/api/cart/client/";
  static const String getProductById = "/auth/api/product/client/";
  static const String orderCreate = "/auth/api/order/client/";
  static const String cartDelete = "/auth/api/cart/client/";
  static const String appointmentApprove = '/auth/api/appointment/approve';
  static const String getProductCategoryUrl =
      "/auth/api/product-category/client";
  static const String checkMemberStatusUrl = "auth/api/crm-members/is-active";
  static const String orderHistory = "/auth/api/order/client/";
}
