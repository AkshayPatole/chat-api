import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:flutter/material.dart';

class CommonBottomSheet {
  static void show({
    required Widget body,
    bool isDismissible = true,
    bool enableDrag = true,
    BoxConstraints? constraints,
    VoidCallback? onClose, 
  }) {
    showModalBottomSheet(
      context: LocalStorageKeyStrings.appNavKey.currentContext!,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      constraints: constraints,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: body,
        );
      },
    ).then((_) {
      if (onClose != null) {
        onClose();
      }
    });
  }

  static hideBottomSheet() {
    Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
  }
}
