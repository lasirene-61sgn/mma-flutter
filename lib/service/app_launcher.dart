import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mmp_official/service/toaster.dart';

class AppLauncher {
  /// Launches phone dialer
  static Future<void> launchCall(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      Toaster.showError('No phone number available');
      return;
    }

    final Uri uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
      }
    } catch (e) {
      debugPrint('Error launching call: $e');
      Toaster.showError('Could not launch phone dialer');
    }
  }

  /// Launches SMS app with optional pre-filled message body
  static Future<void> launchSms(String phone, {String? message}) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanPhone.isEmpty) {
      Toaster.showError('No phone number available');
      return;
    }

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: cleanPhone,
      queryParameters: (message != null && message.isNotEmpty)
          ? {'body': message}
          : null,
    );
    try {
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      } else {
        await launchUrl(smsUri, mode: LaunchMode.externalNonBrowserApplication);
      }
    } catch (e) {
      debugPrint('Error launching SMS: $e');
      Toaster.showError('Could not launch SMS');
    }
  }

  /// Launches WhatsApp via app scheme or wa.me web URL with optional message
  static Future<void> launchWhatsApp(String phone, {String? message}) async {
    String cleanNumber = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanNumber.isEmpty) {
      Toaster.showError('No WhatsApp number available');
      return;
    }

    if (cleanNumber.length == 10) {
      cleanNumber = '91$cleanNumber';
    }

    final encodedMessage = message != null && message.isNotEmpty
        ? Uri.encodeComponent(message)
        : '';
    final textParam = encodedMessage.isNotEmpty ? '&text=$encodedMessage' : '';
    final webTextParam = encodedMessage.isNotEmpty ? '?text=$encodedMessage' : '';

    final Uri appUri = Uri.parse('whatsapp://send?phone=$cleanNumber$textParam');
    final Uri webUri = Uri.parse('https://wa.me/$cleanNumber$webTextParam');

    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalNonBrowserApplication);
        return;
      }
    } catch (e) {
      debugPrint('WhatsApp scheme launch error: $e');
    }

    try {
      final launched = await launchUrl(webUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        Toaster.showError('Could not open WhatsApp');
      }
    } catch (e) {
      debugPrint('WhatsApp web url launch error: $e');
      Toaster.showError('Could not open WhatsApp');
    }
  }

  /// Launches email app
  static Future<void> launchEmail(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty) {
      Toaster.showError('No email available');
      return;
    }

    final Uri emailUri = Uri.parse('mailto:$cleanEmail');
    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        await launchUrl(emailUri, mode: LaunchMode.externalNonBrowserApplication);
      }
    } catch (e) {
      debugPrint('Error launching email: $e');
      Toaster.showError('Could not launch email app');
    }
  }
}
