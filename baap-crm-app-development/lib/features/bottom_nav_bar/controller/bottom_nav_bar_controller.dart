import 'package:baap_crm_app/features/bottom_nav_bar/repo/notification_configuration_repo.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/notification_configuration_model.dart';
import '../model/permission_response_model.dart';

class BottomNavBarController extends GetxController {
  int _bottomNavIndex = 0;
  final String bottomBarWidgetKey = 'bottomBarWidgetKey';
  final NotificationConfigurationRepo _repo = NotificationConfigurationRepo();

  List<String> _bottomNavIconPaths = [];
  List<String> _navigationRoutes = [];
  List<NavigationItem> _allowedNavItems = []; // Store allowed items
  bool _hasNoPermissions = false;
  bool _hasApiError = false;

  String? _roleId;
  UserPermissionResponseModel? _userPermissionResponseModel;
  NotificationConfigurationResponse? notificationConfigurationResponse;

  /// Getters
  int get getBottomNavIndex => _bottomNavIndex;
  List<String> get getBottomNavIconPaths => _bottomNavIconPaths;
  bool get hasApiError => _hasApiError;
  bool get hasNoPermissions => _hasNoPermissions;

  static BottomNavBarController to() {
    if (!Get.isRegistered<BottomNavBarController>()) {
      Get.lazyPut<BottomNavBarController>(() => BottomNavBarController());
    }
    return Get.find<BottomNavBarController>();
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotificationSettings();
  }

  /// ✅ Update nav index only if changed
  void updateBottomNavIndex(int newIndex) {
    if (newIndex == _bottomNavIndex) {
      return;
    }

    _bottomNavIndex = newIndex;
    update([bottomBarWidgetKey]);
    navigateToNewRoute(newIndex);
  }

  void navigateToNewRoute(int index) {
    if (index >= 0 && index < _allowedNavItems.length) {
      final targetRoute = _allowedNavItems[index].route;
      LocalStorageKeyStrings.appNavKey.currentContext?.go(targetRoute);
    } else {
      LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.homeScreen);
    }
  }

  Future<void> fetchNotificationSettings() async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      notificationConfigurationResponse = await _repo.getNotificationSetting(
        clienId: clientId,
      );
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later.");
    }
  }

  bool isLoading = false;
  void _setLoading(bool value) {
    isLoading = value;
    update([bottomBarWidgetKey]);
  }

  Future<void> fetchBottomNavData() async {
    try {
      _setLoading(true);
      _hasApiError = false;
      if (_userPermissionResponseModel != null &&
          _userPermissionResponseModel!.permissions != null &&
          _userPermissionResponseModel!.permissions!.isNotEmpty) {
        _setupNavigation();
        _setLoading(false);
        return;
      }

      //  Data   nasel tr API call kela
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _roleId = GetStorage().read(LocalStorageKeyStrings.roleId.toString());

      try {
        _userPermissionResponseModel = await _repo
            .getBottomeUserPermission(clienId: clientId, roleId: _roleId)
            .timeout(const Duration(seconds: 30));
      } catch (e) {
        _userPermissionResponseModel = null;
        _hasApiError = true;
      }

      if (!_hasApiError) {
        _setupNavigation();
      }

      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _hasApiError = true;
    }
  }

  /// Permission-wise navigation setup
  void _setupNavigation() {
    _hasNoPermissions = false;

    final apiPermissionCodes = _userPermissionResponseModel?.permissions
            ?.map((p) => p.permission?.code ?? "")
            .where((code) => code.isNotEmpty)
            .toSet() ??
        {};
    _allowedNavItems = [_navigationConfig.first];
    for (int i = 1; i < _navigationConfig.length; i++) {
      final navItem = _navigationConfig[i];
      if (apiPermissionCodes.contains(navItem.permissionCode)) {
        _allowedNavItems.add(navItem);
      }
    }

    _bottomNavIconPaths = _allowedNavItems
        .map((e) => AppImages.bottomNavIconPaths[e.iconIndex])
        .toList();

    _navigationRoutes = _allowedNavItems.map((e) => e.route).toList();
    if (_bottomNavIndex >= _allowedNavItems.length) {
      _bottomNavIndex = 0;
    }

    update([bottomBarWidgetKey]);
  }

  bool handleBackNavigation() {
    updateBottomNavIndex(0);
    return true;
  }

  bool hasPermission(String code, String action) {
    return _userPermissionResponseModel?.permissions?.any((p) =>
            (p.permission?.code?.toLowerCase().trim() ==
                code.toLowerCase().trim()) &&
            (p.actions?.any((a) =>
                    (a ?? '').toLowerCase().trim() ==
                    action.toLowerCase().trim()) ??
                false)) ??
        false;
  }

  /// Navigation configuration
  final List<NavigationItem> _navigationConfig = [
    NavigationItem(
      moduleName: 'Manage Calls',
      iconIndex: 0,
      route: AppRouter.homeScreen,
      permissionCode: "MC",
    ),
    NavigationItem(
      moduleName: 'Leads',
      iconIndex: 1,
      route: AppRouter.leads,
      permissionCode: 'CL',
    ),
    NavigationItem(
      moduleName: 'Campaign',
      iconIndex: 2,
      route: AppRouter.campaignsScreen,
      permissionCode: 'CMP',
    ),
    NavigationItem(
      moduleName: 'SalesMan Trip',
      iconIndex: 3,
      route: AppRouter.chartScreen,
      permissionCode: 'ST',
    ),
    NavigationItem(
      moduleName: 'CRM Reports',
      iconIndex: 4,
      route: AppRouter.chartMainReportScreen,
      permissionCode: 'CRR',
    ),
    NavigationItem(
      moduleName: 'Products',
      iconIndex: 5,
      route: AppRouter.productScreen,
      permissionCode: 'P',
    ),
    NavigationItem(
      moduleName: 'appointments',
      iconIndex: 6,
      route: AppRouter.appointmentScreen,
      permissionCode: 'A',
    ),
    NavigationItem(
      moduleName: 'My Tasks',
      iconIndex: 7,
      route: AppRouter.taskScreen,
      permissionCode: 'MT',
    ),
  ];
}

class NavigationItem {
  final String moduleName;
  final int iconIndex;
  final String route;
  final String permissionCode;

  NavigationItem({
    required this.moduleName,
    required this.iconIndex,
    required this.route,
    required this.permissionCode,
  });
}
