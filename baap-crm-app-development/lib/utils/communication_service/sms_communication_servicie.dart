import 'package:sms_sender/sms_sender.dart';
import 'package:permission_handler/permission_handler.dart';

import '../logger_service.dart';

class SmsService {
  Future<bool> sendSms({required String to, required String message}) async {
    try {
      var status = await Permission.sms.status;
      if (!status.isGranted) {
        status = await Permission.sms.request();
      }

      if (status.isGranted) {
        SmsSender.sendSms(message: message, phoneNumber: to, simSlot: 0);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      LoggerService.log('SMS sending failed: $e');
      return false;
    }
  }
}
