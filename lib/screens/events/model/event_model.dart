class Event {
  final int id;
  final String name;
  final String description;
  final DateTime postedDate;
  final String? venue;
  final DateTime? arrivalAt;
  final DateTime? departureAt;
  final String? schedule;
  final Map<String, dynamic>? foodArrangements;
  final Map<String, dynamic>? transportArrangements;
  final Map<String, dynamic>? availableOptions;
  final DateTime? lastConfirmationDate;
  final bool isRegistrationOpen;
  final bool isReadOnly;
  final bool canRegister;
  final bool canModify;
  final bool canAccept;
  final bool canReject;
  final String status;
  final String srcfStatus;
  final String? registrationStage;
  final String? cancellationPolicy;
  final Map<String, dynamic>? coordinator;
  final Map<String, dynamic>? payment;
  final String imagePath;
  final List<String> imagePaths;

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.postedDate,
    this.venue,
    this.arrivalAt,
    this.departureAt,
    this.schedule,
    this.foodArrangements,
    this.transportArrangements,
    this.availableOptions,
    this.lastConfirmationDate,
    this.isRegistrationOpen = false,
    this.isReadOnly = false,
    this.canRegister = false,
    this.canModify = false,
    this.canAccept = false,
    this.canReject = false,
    this.status = '',
    required this.srcfStatus,
    this.registrationStage,
    this.cancellationPolicy,
    this.coordinator,
    this.payment,
    required this.imagePath,
    required this.imagePaths,
  });

  bool get canShowActionButtons {
    if (isReadOnly) return false;
    if (lastConfirmationDate != null) {
      final endOfConfirmDay = DateTime(
        lastConfirmationDate!.year,
        lastConfirmationDate!.month,
        lastConfirmationDate!.day,
        23,
        59,
        59,
      );
      if (DateTime.now().isAfter(endOfConfirmDay)) {
        return false;
      }
    }
    return true;
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    final banner = (json['banner_image_url'] ?? json['image_path_url'] ?? json['image_path'] ?? '').toString();
    final rawPaths = (json['image_paths_url'] as List? ?? json['image_paths'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    if (rawPaths.isEmpty && banner.isNotEmpty) {
      rawPaths.add(banner);
    }

    return Event(
      id: json['id'] ?? 0,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? json['schedule'] ?? '').toString(),
      postedDate: DateTime.tryParse((json['programme_date'] ?? json['posted_date'] ?? '').toString()) ??
          DateTime.now(),
      venue: json['venue']?.toString(),
      arrivalAt: json['arrival_at'] != null ? DateTime.tryParse(json['arrival_at'].toString()) : null,
      departureAt: json['departure_at'] != null ? DateTime.tryParse(json['departure_at'].toString()) : null,
      schedule: json['schedule']?.toString(),
      foodArrangements: json['food_arrangements'] is Map<String, dynamic>
          ? json['food_arrangements'] as Map<String, dynamic>
          : null,
      transportArrangements: json['transport_arrangements'] is Map<String, dynamic>
          ? json['transport_arrangements'] as Map<String, dynamic>
          : null,
      availableOptions: json['available_options'] is Map<String, dynamic>
          ? json['available_options'] as Map<String, dynamic>
          : null,
      lastConfirmationDate: json['last_confirmation_date'] != null
          ? DateTime.tryParse(json['last_confirmation_date'].toString())
          : null,
      isRegistrationOpen: json['is_registration_open'] == true,
      isReadOnly: json['is_read_only'] == true,
      canRegister: json['can_register'] == true,
      canModify: json['can_modify'] == true,
      canAccept: json['can_accept'] == true,
      canReject: json['can_reject'] == true,
      status: (json['status'] ?? '').toString(),
      srcfStatus: (json['registration_status'] ?? json['rsvp_status'] ?? '').toString(),
      registrationStage: json['registration_stage']?.toString(),
      cancellationPolicy: json['cancellation_policy']?.toString(),
      coordinator: json['coordinator'] is Map<String, dynamic>
          ? json['coordinator'] as Map<String, dynamic>
          : null,
      payment: json['payment'] is Map<String, dynamic>
          ? json['payment'] as Map<String, dynamic>
          : null,
      imagePath: banner,
      imagePaths: rawPaths,
    );
  }
}
