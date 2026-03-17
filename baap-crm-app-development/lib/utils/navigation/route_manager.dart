import 'package:baap_crm_app/features/billing/controller/billing_controller.dart';
import 'package:baap_crm_app/features/billing/view/billing_screen.dart';
import 'package:baap_crm_app/features/campaigns/controller/campaign_lead_controller.dart';
import 'package:baap_crm_app/features/campaigns/view/campaigns_leads_screen.dart';
import 'package:baap_crm_app/features/chat_reports/view/main_chart_report_screen.dart';
import 'package:baap_crm_app/features/salese_man_trip/widget/trip_all_leads.dart';
import 'package:baap_crm_app/features/home/view/create_document_lead_screen.dart';
import 'package:baap_crm_app/features/lead/widget/personal_details_bottom.dart';
import 'package:baap_crm_app/features/profile/controller/create_member_controller.dart';
import 'package:baap_crm_app/features/task/controller/task_controller.dart';
import 'package:baap_crm_app/features/task/controller/task_create_controller.dart';
import 'package:baap_crm_app/features/task/view/task_create_screen.dart';
import 'package:baap_crm_app/features/task/view/task_screen.dart';
import 'package:baap_crm_app/features/task/widget/view_task_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../features/appointment_screen/controller/appointment_controller.dart';
import '../../features/appointment_screen/view/appointment_screen.dart';
import '../../features/billing/view/cart_list_screen.dart';
import '../../features/billing/view/product_detail_screen.dart';
import '../../features/billing/view/order_history_screen.dart';
import '../../features/book_appoinment/controller/book_appoinment_controller.dart';
import '../../features/book_appoinment/view/book_appoinment_screen.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../../features/bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../../features/campaigns/controller/campaigns_controller.dart';
import '../../features/campaigns/view/campaigns_screen.dart';
import '../../features/chat_reports/controller/report_controller.dart';
import '../../features/payment/controller/payment_controller.dart';
import '../../features/payment/view/payment_screen.dart';
import '../../features/salese_man_trip/chart_trip_controller/chart_trip_controller.dart';
import '../../features/group/controller/group_controller.dart';
import '../../features/group/view/group_screen.dart';
import '../../features/home/controller/action_contact_controller.dart';
import '../../features/home/controller/home_controller.dart';
import '../../features/home/controller/notification_controller.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/home/view/today_in_action_screen.dart';
import '../../features/lead/controller/lead_controller.dart';
import '../../features/salese_man_trip/view/salese_man_trip_screen.dart';
import '../../features/lead/view/lead_details_screen.dart';
import '../../features/leads/controller/leads_controller.dart';
import '../../features/leads/view/leads_screen.dart';
import '../../features/login_screen/controller/login_controller.dart';
import '../../features/login_screen/view/login_screen.dart';
import '../../features/profile/controller/image_picker_controller.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/profile/controller/theme_controller.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/splash/controller/splash_controller.dart';
import '../../features/splash/view/splsh_screen.dart';
import '../../features/trip/controller/trip_controller.dart';
import '../../features/trip/view/trip_screen.dart';
import '../constants/app_strings/local_storage_key_strings.dart';

class AppRouter {
  static const String defaultLocation = "/";
  static const String splashScreen = '/splash-screen';
  static const String bottomNavBar = '/bottom-nav-bar';
  static const String homeScreen = '/home-screen';
  static const String group = '/group-Screen';
  static const String chartScreen = '/chart-screen';
  static const String loginScreen = '/login-screen';
  static const String leadDetailsScreen = '/lead-details-screen';
  static const String profileScreen = '/profile-screen';
  static const String actionTodayScreen = '/action-today-screen';
  static const String leads = '/leads';
  static const String campaignsScreen = '/campaigns-screen';
  static const String personalDetailsBottom = "/personal-details-bottom-screen";
  static const String campaignLeadScreen = '/campaign-lead-screen';
  static const String tripScreen = '/trip-screen';
  static const String createDocumentLead = "/document-lead-screen";
  static const String tripLeadsScreen = '/tripleads-screen';
  static const String chartMainReportScreen = '/chart-main-report-screen';
  static const String paymentScreen = '/payment-screen';
  static const String taskScreen = '/task-screen';
  static const String viewTaskScreen = '/view-task-screen';
  static const String taskCreateScreen = '/create-task-screen';

  static const String appointmentScreen = '/appointment-screen';
  static const String bookAppoinmentScreen = '/book-appointment-screen';
  static const String productScreen = "/billing-screen";
  static const String permissioinDeniedScreen = '/permision-denied-screen';
  static const String cartlist = "/cart-list-screen";
  static const String productDetail = "/product-detail-screen";
  static const String orderHistoryScreen = '/order-history-screen';

  // Define routes
  static final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: defaultLocation,
    routes: [
      GoRoute(
        path: defaultLocation,
        pageBuilder: (context, state) {
          Get.put<ThemeController>(ThemeController());
          bool isLogin =
              GetStorage().read(LocalStorageKeyStrings.isLogin) ?? false;
          if (isLogin) {
            Get.put<BottomNavBarController>(BottomNavBarController(),
                permanent: true);
            Get.put<TripController>(TripController(), permanent: true);

            Get.lazyPut<HomeController>(() => HomeController());
            return hcCustomTransitionPage(const HomeScreen());
          } else {
            Get.lazyPut<LoginController>(() => LoginController());
            Get.lazyPut<HomeController>(() => HomeController());
            return hcCustomTransitionPage(const LoginScreen());
          }
        },
      ),
      GoRoute(
        path: bottomNavBar,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          return hcCustomTransitionPage(const BottomNavBar());
        },
      ),
      GoRoute(
        path: splashScreen,
        pageBuilder: (context, state) {
          Get.lazyPut(() => SplashController());
          return hcCustomTransitionPage(const SplshScreen());
        },
      ),
      GoRoute(
        path: actionTodayScreen,
        pageBuilder: (context, state) {
          Get.lazyPut(() => ActionContactController());
          return hcCustomTransitionPage(
            const TodayInActionScreen(),
          );
        },
      ),
      GoRoute(
        path: group,
        pageBuilder: (context, state) {
          Get.lazyPut<GroupController>(
            () => GroupController(),
          );
          Get.lazyPut<NotificationController>(
            () => NotificationController(),
          );
          return hcCustomTransitionPage(const GroupScreen());
        },
      ),
      GoRoute(
        path: homeScreen,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);

          Get.lazyPut<HomeController>(
            () => HomeController(),
          );
          return hcCustomTransitionPage(const HomeScreen());
        },
      ),
      GoRoute(
        path: createDocumentLead,
        pageBuilder: (context, state) {
          final Map<String, dynamic> extra =
              state.extra as Map<String, dynamic>;
          Get.lazyPut<HomeController>(
            () => HomeController(),
          );
          return hcCustomTransitionPage(CreateDocumentLeadScreen(
            response: extra,
          ));
        },
      ),
      GoRoute(
        path: chartScreen,
        pageBuilder: (context, state) {
          return hcCustomTransitionPage(const TripScreen());
        },
      ),
      GoRoute(
        path: loginScreen,
        pageBuilder: (context, state) {
          Get.lazyPut(() => LoginController());
          return hcCustomTransitionPage(const LoginScreen());
        },
      ),
      GoRoute(
        path: AppRouter.leadDetailsScreen,
        builder: (context, state) {
          final leadId = state.extra as String?;

          if (leadId == null) {
            return const Scaffold(
              body: Center(child: Text("No Lead ID Provided")),
            );
          }

          // Inject controller
          Get.lazyPut<LeadDetailController>(
            () => LeadDetailController(leadIds: leadId),
          );

          // ✅ Pass leadId to screen here
          return LeadDetailScreen(leadId: leadId);
        },
      ),
      GoRoute(
        path: leads,
        pageBuilder: (context, state) {
          Get.lazyPut<LeadsController>(() => LeadsController());
          Get.lazyPut<LeadDetailController>(() => LeadDetailController());
          Get.lazyPut<ProfileController>(() => ProfileController());
          return hcCustomTransitionPage(const LeadsScreen());
        },
      ),
      GoRoute(
        path: campaignsScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<CampaignsController>(() => CampaignsController());
          return hcCustomTransitionPage(const CampaignsScreen());
        },
      ),
      GoRoute(
        path: tripScreen,
        pageBuilder: (context, state) {
          Get.put<TripController>(TripController(), permanent: true);
          return hcCustomTransitionPage(const TripTrackingScreen());
        },
      ),
      GoRoute(
        path: personalDetailsBottom,
        pageBuilder: (context, state) {
          Get.lazyPut<LeadDetailController>(() => LeadDetailController());
          return hcCustomTransitionPage(PersonalDetailsBottom(
            controller: Get.find<LeadDetailController>(),
          ));
        },
      ),
      GoRoute(
          path: profileScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<ProfileController>(() => ProfileController());
            Get.lazyPut<ImagePickerController>(() => ImagePickerController());
            Get.lazyPut<CreateMemberController>(() => CreateMemberController());
            Get.lazyPut<GroupController>(() => GroupController());
            return hcCustomTransitionPage(const ProfileScreen());
          }),
      GoRoute(
        path: campaignLeadScreen,
        pageBuilder: (context, state) {
          final Map<String, dynamic>? extra =
              state.extra as Map<String, dynamic>?;
          Get.lazyPut<CampaignLeadsController>(() => CampaignLeadsController());
          return hcCustomTransitionPage(
            CampaignLeadsScreen(
              campaignId: extra?['campaignId'],
            ),
          );
        },
      ),
      GoRoute(
        path: AppRouter.tripLeadsScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ChartTripController>(() => ChartTripController());
          Get.lazyPut<LeadsController>(() => LeadsController());
          final tripId = state.uri.queryParameters['tripId'];
          return hcCustomTransitionPage(TripAllLeads(tripId: tripId));
        },
      ),
      GoRoute(
        path: chartScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ChartTripController>(() => ChartTripController());
          return hcCustomTransitionPage(const TripScreen());
        },
      ),
      GoRoute(
        path: chartMainReportScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ReportsController>(() => ReportsController());
          return hcCustomTransitionPage(const MainChartReportScreen());
        },
      ),
      GoRoute(
        path: paymentScreen,
        pageBuilder: (context, state) {
          Get.put<PaymentController>(
            PaymentController(),
          );
          return hcCustomTransitionPage(const PaymentScreen());
        },
      ),
      GoRoute(
        path: taskScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TaskController>(
            () => TaskController(),
          );
          return hcCustomTransitionPage(const TaskScreen());
        },
      ),
      GoRoute(
        path: taskCreateScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TaskCreateController>(
            () => TaskCreateController(),
          );
          // Get.lazyPut<CalendarController>(() => CalendarController());
          return hcCustomTransitionPage(const TaskCreateScreen());
        },
      ),
      GoRoute(
        path: viewTaskScreen + '/:taskId',
        pageBuilder: (context, state) {
          final taskId = state.pathParameters['taskId']!;
          return hcCustomTransitionPage(ViewTaskWidget(taskId: taskId));
        },
      ),
      GoRoute(
        path: AppRouter.appointmentScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<GetAllAppoinmentController>(
            () => GetAllAppoinmentController(),
          );
          return hcCustomTransitionPage(const GetAllAppoinmentScreen());
        },
      ),
      GoRoute(
        path: AppRouter.bookAppoinmentScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<BookAppoinmentController>(
            () => BookAppoinmentController(),
          );
          Get.lazyPut<TaskCreateController>(
            () => TaskCreateController(),
          );
          // Get.lazyPut<CalendarController>(
          //   () => CalendarController(),
          // );
          return hcCustomTransitionPage(const BookAppoinmentScreen());
        },
      ),
      GoRoute(
        path: productScreen,
        pageBuilder: (context, state) {
          Get.put<BillingController>(
            BillingController(),
          );
          return hcCustomTransitionPage(const ProductScreen());
        },
      ),
      GoRoute(
        path: cartlist,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          // Get.lazyPut(() => BillingController());
          if (extra != null) {
            return hcCustomTransitionPage(
              CartListScreen(
                  productId: extra['productId'] ?? '',
                  currencyType: extra['currencyType'] ?? ''),
            );
          }
          return hcCustomTransitionPage(const CartListScreen(
            productId: "",
            currencyType: "",
          ));
        },
      ),
      GoRoute(
        path: productDetail,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra != null) {
            return hcCustomTransitionPage(
              ProductDetailScreen(
                productId: extra['productId'] ?? '',
                productName: extra['productName'] ?? '',
                productCompanyName: extra['productCompanyName'] ?? '',
                productImage: extra['productImage'] ?? '',
                buyingPrice: extra['buyingPrice'] ?? 0.0,
                marketPrice: extra['marketPrice'] ?? 0.0,
                currencyType: extra['currencyType'] ?? '',
                unitType: extra['unitType'] ?? '',
              ),
            );
          }
          return hcCustomTransitionPage(const ProductDetailScreen(
            productId: '',
            productName: '',
            productCompanyName: '',
            productImage: '',
            buyingPrice: 0.0,
            marketPrice: 0.0,
            currencyType: '',
            unitType: '',
          ));
        },
      ),
      GoRoute(
        path: orderHistoryScreen,
        pageBuilder: (context, state) {
          if (!Get.isRegistered<BillingController>()) {
            Get.put<BillingController>(BillingController());
          }
          return hcCustomTransitionPage(const OrderHistoryScreen());
        },
      ),
    ],
  );
}

CustomTransitionPage<dynamic> hcCustomTransitionPage(Widget widget) {
  return CustomTransitionPage(
    child: widget,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
