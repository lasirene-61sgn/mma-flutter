import 'dart:convert';
import 'package:mmp_official/service/api/local_storage/shared_preference.dart';

class UserPermissions {
  final String role;
  final bool isFamilyViewer;
  final bool canRegisterEvents;
  final bool canModifyEvents;
  final bool canMakePayments;
  final bool canEditProfile;
  final bool canManageFamily;
  final bool canVotePolls;
  final bool canViewEvents;
  final bool canViewDirectory;
  final bool canViewBirthdaysAnniversaries;

  const UserPermissions({
    this.role = 'primary',
    this.isFamilyViewer = false,
    this.canRegisterEvents = true,
    this.canModifyEvents = true,
    this.canMakePayments = true,
    this.canEditProfile = true,
    this.canManageFamily = true,
    this.canVotePolls = true,
    this.canViewEvents = true,
    this.canViewDirectory = true,
    this.canViewBirthdaysAnniversaries = true,
  });

  factory UserPermissions.fromJson(Map<String, dynamic> json) {
    return UserPermissions(
      role: (json['role'] ?? 'primary').toString(),
      isFamilyViewer: json['is_family_viewer'] == true,
      canRegisterEvents: json['can_register_events'] ?? true,
      canModifyEvents: json['can_modify_events'] ?? true,
      canMakePayments: json['can_make_payments'] ?? true,
      canEditProfile: json['can_edit_profile'] ?? true,
      canManageFamily: json['can_manage_family'] ?? true,
      canVotePolls: json['can_vote_polls'] ?? true,
      canViewEvents: json['can_view_events'] ?? true,
      canViewDirectory: json['can_view_directory'] ?? true,
      canViewBirthdaysAnniversaries: json['can_view_birthdays_anniversaries'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'is_family_viewer': isFamilyViewer,
        'can_register_events': canRegisterEvents,
        'can_modify_events': canModifyEvents,
        'can_make_payments': canMakePayments,
        'can_edit_profile': canEditProfile,
        'can_manage_family': canManageFamily,
        'can_vote_polls': canVotePolls,
        'can_view_events': canViewEvents,
        'can_view_directory': canViewDirectory,
        'can_view_birthdays_anniversaries': canViewBirthdaysAnniversaries,
      };

  static const String _storageKey = 'user_permissions';
  static UserPermissions _cached = const UserPermissions();

  static UserPermissions get current {
    final raw = SharedPreferencesHelper().getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _cached = UserPermissions.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {}
    }
    return _cached;
  }

  static Future<void> saveFromJson(Map<String, dynamic>? json) async {
    if (json == null) return;
    _cached = UserPermissions.fromJson(json);
    await SharedPreferencesHelper().init();
    await SharedPreferencesHelper().setString(_storageKey, jsonEncode(_cached.toJson()));
  }

  static Future<void> clear() async {
    _cached = const UserPermissions();
    await SharedPreferencesHelper().remove(_storageKey);
  }
}
