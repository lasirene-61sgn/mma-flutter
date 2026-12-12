import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mmp_official/main.dart';
import 'package:mmp_official/screens/dashboard/model/dashboard_model.dart';
import 'package:mmp_official/screens/dashboard/ui/wish_bottom_sheet.dart';
import 'package:mmp_official/service/app_launcher.dart';

class CelebrationDialog extends StatefulWidget {
  final List<BirthdayModel> birthdays;
  final List<BirthdayModel> anniversaries;
  final VoidCallback onClose;

  const CelebrationDialog({
    super.key,
    required this.birthdays,
    required this.anniversaries,
    required this.onClose,
  });

  static Future<void> show(
    BuildContext context, {
    required List<BirthdayModel> birthdays,
    required List<BirthdayModel> anniversaries,
    required VoidCallback onClose,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CelebrationDialog(
        birthdays: birthdays,
        anniversaries: anniversaries,
        onClose: onClose,
      ),
    );
  }

  @override
  State<CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<CelebrationDialog> {
  late final PageController _birthdayPageController;
  late final PageController _anniversaryPageController;
  int _selectedTab = 0; // 0 = Birthdays, 1 = Anniversaries
  int _birthdayPage = 0;
  int _anniversaryPage = 0;

  bool get _hasBirthdays => widget.birthdays.isNotEmpty;
  bool get _hasAnniversaries => widget.anniversaries.isNotEmpty;
  bool get _hasBoth => _hasBirthdays && _hasAnniversaries;

  @override
  void initState() {
    super.initState();
    _birthdayPageController = PageController();
    _anniversaryPageController = PageController();
    if (!_hasBirthdays && _hasAnniversaries) {
      _selectedTab = 1;
    }
  }

  @override
  void dispose() {
    _birthdayPageController.dispose();
    _anniversaryPageController.dispose();
    super.dispose();
  }

  void _handleClose() {
    widget.onClose();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isBirthdayTab = _selectedTab == 0;
    final activeList = isBirthdayTab ? widget.birthdays : widget.anniversaries;
    final activeController = isBirthdayTab ? _birthdayPageController : _anniversaryPageController;
    final activePage = isBirthdayTab ? _birthdayPage : _anniversaryPage;
    final total = activeList.length;

    return PopScope(
      canPop: false,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Header: Tabs (if both) or single badge + Close button
              Row(
                children: [
                  Expanded(
                    child: _hasBoth
                        ? Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildTabButton(
                                    label: '🎂 Birthdays (${widget.birthdays.length})',
                                    isSelected: _selectedTab == 0,
                                    onTap: () => setState(() => _selectedTab = 0),
                                  ),
                                ),
                                Expanded(
                                  child: _buildTabButton(
                                    label: '💐 Anniversary (${widget.anniversaries.length})',
                                    isSelected: _selectedTab == 1,
                                    onTap: () => setState(() => _selectedTab = 1),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: MMPApp.maroon.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _hasBirthdays
                                    ? '🎂 Birthdays (${widget.birthdays.length})'
                                    : '💐 Anniversaries (${widget.anniversaries.length})',
                                style: const TextStyle(
                                  color: MMPApp.maroon,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _handleClose,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.black54, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Slider for active tab
              SizedBox(
                height: 330,
                child: PageView.builder(
                  key: ValueKey(_selectedTab),
                  controller: activeController,
                  itemCount: total,
                  onPageChanged: (index) {
                    setState(() {
                      if (isBirthdayTab) {
                        _birthdayPage = index;
                      } else {
                        _anniversaryPage = index;
                      }
                    });
                  },
                  itemBuilder: (context, index) {
                    return _buildSlide(
                      activeList[index],
                      isBirthdayTab ? WishType.birthday : WishType.anniversary,
                    );
                  },
                ),
              ),
              if (total > 1) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: activePage > 0
                          ? () => activeController.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                              )
                          : null,
                      icon: const Icon(Icons.chevron_left),
                      iconSize: 22,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 10),
                    ...List.generate(total, (index) {
                      final isActive = index == activePage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: isActive ? MMPApp.maroon : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                    const SizedBox(width: 10),
                    IconButton(
                      onPressed: activePage < total - 1
                          ? () => activeController.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                              )
                          : null,
                      icon: const Icon(Icons.chevron_right),
                      iconSize: 22,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? MMPApp.maroon : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildSlide(BirthdayModel member, WishType type) {
    final isBirthday = type == WishType.birthday;
    final badgeText = isBirthday ? "Today's Birthday 🎂" : "Today's Anniversary 💐";
    final subtitle = [
      if (member.occupation != null && member.occupation!.trim().isNotEmpty)
        member.occupation!.trim(),
      if (member.city != null && member.city!.trim().isNotEmpty)
        member.city!.trim()
      else if (member.nativePlace != null && member.nativePlace!.trim().isNotEmpty)
        member.nativePlace!.trim(),
    ].join(' • ');

    final hasPhone = member.mobile.trim().isNotEmpty;
    final hasEmail = member.email != null && member.email!.trim().isNotEmpty;
    final hasWhatsapp =
        (member.whatsapp != null && member.whatsapp!.trim().isNotEmpty) || hasPhone;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            badgeText,
            style: const TextStyle(
              color: MMPApp.maroon,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          CircleAvatar(
            radius: 34,
            backgroundColor: MMPApp.maroon.withValues(alpha: 0.12),
            backgroundImage: (member.image != null && member.image!.isNotEmpty)
                ? NetworkImage(member.image!)
                : null,
            child: (member.image == null || member.image!.isEmpty)
                ? Icon(
                    isBirthday ? Icons.cake : Icons.favorite,
                    color: MMPApp.maroon,
                    size: 30,
                  )
                : null,
          ),
          const SizedBox(height: 10),
          Text(
            member.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          if (hasPhone) ...[
            const SizedBox(height: 4),
            Text(
              member.mobile.trim(),
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (hasPhone || hasEmail)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasPhone) ...[
                  _buildIconAction(
                    icon: const Icon(Icons.call, color: Colors.green, size: 19),
                    color: Colors.green,
                    label: 'Call',
                    onTap: () => AppLauncher.launchCall(member.mobile.trim()),
                  ),
                  const SizedBox(width: 16),
                  _buildIconAction(
                    icon: const Icon(Icons.message, color: Colors.blue, size: 19),
                    color: Colors.blue,
                    label: 'Message',
                    onTap: () => AppLauncher.launchSms(member.mobile.trim()),
                  ),
                ],
                if (hasEmail) ...[
                  if (hasPhone) const SizedBox(width: 16),
                  _buildIconAction(
                    icon: const Icon(Icons.email, color: Colors.red, size: 19),
                    color: Colors.red,
                    label: 'Mail',
                    onTap: () => AppLauncher.launchEmail(member.email!.trim()),
                  ),
                ],
              ],
            ),
          if (hasWhatsapp) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  WishBottomSheet.show(
                    context,
                    name: member.name,
                    phone: member.mobile,
                    whatsapp: member.whatsapp,
                    type: type,
                  );
                },
                icon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  'WhatsApp Wish',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIconAction({
    required Widget icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: icon,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
