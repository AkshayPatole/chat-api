// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/home/model/call_model.dart';

class CommunicationService {
  static final CommunicationService _instance =
      CommunicationService._internal();

  factory CommunicationService() {
    return _instance;
  }

  CommunicationService._internal();
  Future<void> makePhoneCall(String phoneNumber) async {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final Uri phoneUri = Uri(scheme: 'tel', path: cleanedNumber);

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
      } else {
        ToastServices.error(
          'Error',
          'Could not launch phone app',
        );
      }
    } catch (e) {
      ToastServices.error(
        'Error',
        'Failed to make call: $e',
      );
    }
  }

  String _formatPhoneNumberForWhatsApp({required String phoneNumber}) {
    String cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    switch (cleanedNumber) {
      case var number when number.startsWith('91') && number.length == 12:
        return number;
      case var number when number.length == 10:
        return '91$number';
      case var number when number.startsWith('91'):
        return number;
      default:
        return '91$cleanedNumber';
    }
  }

  Future<void> openWhatsAppChat({
    required String phoneNumber,
    String? message,
  }) async {
    Uri whatsappUri;
    final number = _formatPhoneNumberForWhatsApp(phoneNumber: phoneNumber);
    if (message != null && message.isNotEmpty) {
      whatsappUri = Uri.parse(
          'https://wa.me/$number/?text=${Uri.encodeComponent(message)}');
    } else {
      whatsappUri = Uri.parse('https://wa.me/$number');
    }

    try {
      if (await canLaunch(whatsappUri.toString())) {
        await launch(whatsappUri.toString(), forceSafariVC: false);
      } else {
        ToastServices.error(
          'Error',
          'WhatsApp is not installed on this device',
        );
      }
    } catch (e) {
      ToastServices.error(
        'Error',
        'Failed to open WhatsApp: $e',
      );
    }
  }

  /// Handle call action based on CallItem
  Future<void> handleCallAction(CallItem call) async {
    await makePhoneCall(call.phoneNumber);
  }

  /// Handle WhatsApp action based on CallItem
  Future<void> openWhatsAppAction(CallItem call) async {
    await openWhatsAppChat(phoneNumber: call.phoneNumber);
  }
}
