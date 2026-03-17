import 'package:flutter/material.dart';

import 'constants/app_colors.dart';
import 'constants/app_strings/local_storage_key_strings.dart';

class DialogServices {
  static Future<bool> alertMessage(
      {required String title,
      required String msg}) async {
    BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
    if(context == null) return false;
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          surfaceTintColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          content: Text(msg),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
  }
}
