import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mmp_official/main.dart';
import 'package:mmp_official/screens/dashboard/notifier/dashboard_notifier.dart';
import 'package:mmp_official/service/app_launcher.dart';
import 'package:mmp_official/service/toaster.dart';

enum WishType { birthday, anniversary }

class WishBottomSheet extends ConsumerStatefulWidget {
  final String name;
  final String phone;
  final String? whatsapp;
  final WishType type;

  const WishBottomSheet({
    super.key,
    required this.name,
    required this.phone,
    this.whatsapp,
    required this.type,
  });

  static Future<void> show(
    BuildContext context, {
    required String name,
    required String phone,
    String? whatsapp,
    required WishType type,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WishBottomSheet(
        name: name,
        phone: phone,
        whatsapp: whatsapp,
        type: type,
      ),
    );
  }

  @override
  ConsumerState<WishBottomSheet> createState() => _WishBottomSheetState();
}

class _WishBottomSheetState extends ConsumerState<WishBottomSheet> {
  late final TextEditingController _messageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    final name = widget.name.trim();
    final state = ref.read(dashboardNotifierProvider);
    final apiList = widget.type == WishType.birthday
        ? state.birthdayTemplates
        : state.anniversaryTemplates;

    final initialWishes = apiList.map((e) => _formatTemplate(e, name)).toList();

    _messageController = TextEditingController(
      text: initialWishes.isNotEmpty ? initialWishes.first : '',
    );

    if (apiList.isEmpty) {
      Future.microtask(() {
        ref.read(dashboardNotifierProvider.notifier).loadGreetingTemplates();
      });
    }
  }

  String _formatTemplate(String template, String name) {
    return template
        .replaceAll('{{name}}', name)
        .replaceAll('{name}', name);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String get _effectiveWhatsapp {
    if (widget.whatsapp != null && widget.whatsapp!.trim().isNotEmpty) {
      return widget.whatsapp!.trim();
    }
    return widget.phone.trim();
  }

  String get _effectivePhone => widget.phone.trim();

  void _sendWhatsApp() {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      Toaster.showError('Please select or enter a wish message');
      return;
    }
    Navigator.pop(context);
    AppLauncher.launchWhatsApp(_effectiveWhatsapp, message: msg);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final title = widget.type == WishType.birthday ? 'Birthday Wish' : 'Anniversary Wish';
    final dashboardState = ref.watch(dashboardNotifierProvider);
    final apiList = widget.type == WishType.birthday
        ? dashboardState.birthdayTemplates
        : dashboardState.anniversaryTemplates;
    final wishes = apiList.map((e) => _formatTemplate(e, widget.name.trim())).toList();
    if (wishes.isNotEmpty && _messageController.text.isEmpty && _selectedIndex == 0) {
      _messageController.text = wishes.first;
    }

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              // Header with direct Call icon
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: MMPApp.maroon,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.name,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_effectivePhone.isNotEmpty)
                    InkWell(
                      onTap: () => AppLauncher.launchCall(_effectivePhone),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.call, color: Colors.green, size: 22),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Select a wish',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              // Static wish list
              ...List.generate(wishes.length, (index) {
                final wish = wishes[index];
                final isSelected = _selectedIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                      _messageController.text = wish;
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? MMPApp.maroon.withValues(alpha: 0.08)
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? MMPApp.maroon : Colors.grey.shade300,
                        width: isSelected ? 1.4 : 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                          size: 18,
                          color: isSelected ? MMPApp.maroon : Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            wish,
                            style: TextStyle(
                              fontSize: 13,
                              color: isSelected ? Colors.black87 : Colors.grey.shade800,
                              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              const Text(
                'Or enter custom message',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                maxLines: 3,
                minLines: 2,
                onChanged: (_) {
                  if (_selectedIndex != -1) {
                    setState(() => _selectedIndex = -1);
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Type your wish message...',
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MMPApp.maroon, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Send & Direct Call actions
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _sendWhatsApp,
                      icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.white, size: 18),
                      label: const Text(
                        'Send Wish',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  if (_effectivePhone.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        final msg = _messageController.text.trim();
                        if (msg.isEmpty) {
                          Toaster.showError('Please select or enter a wish message');
                          return;
                        }
                        Navigator.pop(context);
                        AppLauncher.launchSms(_effectivePhone, message: msg);
                      },
                      icon: const Icon(Icons.message, color: Colors.blue, size: 18),
                      label: const Text('SMS'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
