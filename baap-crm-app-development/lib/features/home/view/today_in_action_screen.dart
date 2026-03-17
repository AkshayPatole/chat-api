import 'package:baap_crm_app/features/home/controller/action_contact_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import '../widget/action_header_widget.dart';
import '../widget/action_tab_widget.dart';

class TodayInActionScreen extends StatelessWidget {
  const TodayInActionScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    ActionContactController actionContactController = Get.find();
    return Scaffold(
      body: Column(
        children: [
          const ActionHeaderWidget(),
          Expanded(
            child: ActionTabsWidget(
              actionContactController: actionContactController,
            ),
          ),
        ],
      ),
    );
  }
}