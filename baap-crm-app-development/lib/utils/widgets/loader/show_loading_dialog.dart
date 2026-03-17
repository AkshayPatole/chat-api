// Function to show a loading dialog
import 'package:flutter/material.dart';

import '../../constants/app_strings/local_storage_key_strings.dart';
import 'app_lottie_loader.dart';

void showLoadingDialog() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: AppLottieLoader());
        },
      );
    }
  });
}

hideLoadingDialog() {
  Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
}
