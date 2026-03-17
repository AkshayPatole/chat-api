import 'package:baap_crm_app/features/leads/controller/leads_controller.dart';
import 'package:baap_crm_app/features/leads/widget/all_leads_data_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../home/widget/call_count_widget.dart';
import '../../home/widget/header_widget.dart';
import '../widget/create_campaign_tab.dart';
import '../widget/lead_followup_tab_widget.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  late final ThemeController themeController;
  late final LeadsController leadsController;

  @override
  void initState() {
    super.initState();
    themeController = Get.find<ThemeController>();
    leadsController = Get.find<LeadsController>();
  }

  @override
  void dispose() {
    Get.delete<LeadsController>(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      id: themeController.themeId,
      builder: (controller) => Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(children: [
          GetBuilder<LeadsController>(
            id: leadsController.allLeadsKey,
            builder: (controller) {
              
              return Column(
                children: [
                  Container(
                    color: AppColors.skyBlueBackgroundColor,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        20.height,
                        GetBuilder<LeadsController>(
                          id: leadsController.leadCountKey,
                          builder: (controller) => HeaderWidget(
                            title: 'MY LEADS',
                            calls: controller.allLeads,
                          ),
                        ),
                        8.height,
                        GetBuilder<LeadsController>(
                          id: leadsController.leadCountKey,
                          builder: (controller) {
                            final statusData = controller.leadResponseModelCount?.data ?? [];

                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  10.width,
                                  CallCountWidget(
                                    type: "ALL LEADS",
                                    count: controller.allLeads.length,
                                  ),
                                  ...statusData.map((datum) => CallCountWidget(
                                        type: datum.status?.toUpperCase() ?? "UNKNOWN",
                                        count: datum.count ?? 0,
                                      )),
                                ],
                              ),
                            );
                          },
                        )
                      ],
                    ),
                  ),
                  const LeadFollowupTabWidget(),
                  10.height,
                  Expanded(
                    child: GetBuilder<LeadsController>(
                      id: leadsController.allLeadsKey,
                      builder: (controller) {
                        return const AllLeadsDataWidget();
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SvgPicture.asset(
              AppImages.skyBlueBackgroundImage,
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.fitWidth,
            ),
          ),
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: GetBuilder<LeadsController>(
              id: leadsController.bottomUpdateKey,
              builder: (LeadsController controller) {
                return controller.isAnyItemSelected
                    ? const CreateCampaignTab()
                    : const BottomNavBar();
              },
            ),
          ),
        ]),
      ),
    );
  }
}