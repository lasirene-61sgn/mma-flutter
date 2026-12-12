import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mmp_official/main.dart';
import 'package:mmp_official/screens/profile/notifier/profile_notifier.dart';
import 'package:mmp_official/service/permissions/user_permissions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../notifier/events_notifier.dart';
import '../model/event_model.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      ref.read(eventsNotifierProvider.notifier).loadEvents();
      final profileNotifier = ref.read(profileNotifierProvider.notifier);
      final profileState = ref.read(profileNotifierProvider);
      if (profileState.profile == null) {
        profileNotifier.loadProfile();
      }
      if (profileState.familyMember == null || profileState.familyMember!.isEmpty) {
        profileNotifier.loadMember();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventsNotifierProvider);

    return Scaffold(
      backgroundColor: MMPApp.cream,
      body: Column(
        children: [
          // Featured Event Banner
          // Container(
          //   width: double.infinity,
          //   margin: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     gradient: const LinearGradient(
          //       colors: [MMPApp.maroon, MMPApp.maroonLight],
          //       begin: Alignment.topLeft,
          //       end: Alignment.bottomRight,
          //     ),
          //     borderRadius: BorderRadius.circular(20),
          //     boxShadow: [
          //       BoxShadow(
          //         color: MMPApp.maroon.withValues(alpha: 0.3),
          //         blurRadius: 15,
          //         offset: const Offset(0, 5),
          //       ),
          //     ],
          //   ),
          //   child: Stack(
          //     children: [
          //       Positioned(
          //         right: -20,
          //         top: -20,
          //         child: Icon(
          //           Icons.celebration,
          //           size: 120,
          //           color: Colors.white.withValues(alpha: 0.1),
          //         ),
          //       ),
          //       Padding(
          //         padding: const EdgeInsets.all(20),
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: [
          //             Container(
          //               padding: const EdgeInsets.symmetric(
          //                 horizontal: 10,
          //                 vertical: 4,
          //               ),
          //               decoration: BoxDecoration(
          //                 color: MMPApp.orange,
          //                 borderRadius: BorderRadius.circular(20),
          //               ),
          //               child: const Text(
          //                 '🔥 FEATURED',
          //                 style: TextStyle(
          //                   fontSize: 10,
          //                   fontWeight: FontWeight.bold,
          //                   color: Colors.white,
          //                 ),
          //               ),
          //             ),
          //             const SizedBox(height: 12),
          //             const Text(
          //               'Annual Youth Conference 2025',
          //               style: TextStyle(
          //                 fontSize: 20,
          //                 fontWeight: FontWeight.bold,
          //                 color: Colors.white,
          //               ),
          //             ),
          //             const SizedBox(height: 8),
          //             Row(
          //               children: [
          //                 const Icon(
          //                   Icons.calendar_today,
          //                   size: 14,
          //                   color: Colors.white70,
          //                 ),
          //                 const SizedBox(width: 6),
          //                 const Text(
          //                   'Jan 15, 2025',
          //                   style: TextStyle(color: Colors.white70),
          //                 ),
          //                 const SizedBox(width: 16),
          //                 const Icon(
          //                   Icons.location_on,
          //                   size: 14,
          //                   color: Colors.white70,
          //                 ),
          //                 const SizedBox(width: 4),
          //                 const Text(
          //                   'Delhi',
          //                   style: TextStyle(color: Colors.white70),
          //                 ),
          //               ],
          //             ),
          //             const SizedBox(height: 14),
          //             ElevatedButton(
          //               onPressed: () {
          //                 _showRegistrationDialog();
          //               },
          //               style: ElevatedButton.styleFrom(
          //                 backgroundColor: Colors.white,
          //                 foregroundColor: MMPApp.maroon,
          //                 padding: const EdgeInsets.symmetric(
          //                   horizontal: 20,
          //                   vertical: 10,
          //                 ),
          //               ),
          //               child: const Text('Register Now'),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          // Tab Bar
          SizedBox(height: 20,),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: MMPApp.maroon,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: MMPApp.maroon,
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Events List
          Expanded(
            child: state.isLoading && state.pastEvents.isEmpty && state.upcomingEvents.isEmpty
                ? const Center(child: CircularProgressIndicator(color: MMPApp.maroon))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      state.upcomingEvents.isEmpty ? const Center(child: Text('No upcoming events', style: TextStyle(color: Colors.grey))) : _buildDynamicUpcomingEvents(state.upcomingEvents),
                      state.pastEvents.isEmpty ? const Center(child: Text('No past events', style: TextStyle(color: Colors.grey))) : _buildDynamicPastEvents(state.pastEvents),
                    ],
                  ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {
      //     ScaffoldMessenger.of(context).showSnackBar(
      //       SnackBar(
      //         content: const Text('Suggest event feature coming soon!'),
      //         backgroundColor: MMPApp.maroon,
      //         behavior: SnackBarBehavior.floating,
      //         shape: RoundedRectangleBorder(
      //           borderRadius: BorderRadius.circular(10),
      //         ),
      //       ),
      //     );
      //   },
      //   backgroundColor: MMPApp.maroon,
      //   icon: const Icon(Icons.add, color: Colors.white),
      //   label: const Text(
      //     'Suggest Event',
      //     style: TextStyle(color: Colors.white),
      //   ),
      // ),
    );
  }

  Widget _buildDynamicUpcomingEvents(List<Event> events) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: events.length + 1,
      itemBuilder: (context, index) {
        if (index == events.length) return const SizedBox(height: 80);
        final event = events[index];
        final dateStr = '${event.postedDate.day}/${event.postedDate.month}/${event.postedDate.year}';
        return _buildEventCard(
          event: event,
          date: dateStr,
          color: MMPApp.orange,
          isRegistrationOpen: event.canShowActionButtons,
        );
      },
    );
  }

  Widget _buildDynamicPastEvents(List<Event> events) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: events.length + 1,
      itemBuilder: (context, index) {
        if (index == events.length) return const SizedBox(height: 80);
        final event = events[index];
        final dateStr = '${event.postedDate.day}/${event.postedDate.month}/${event.postedDate.year}';
        return _buildEventCard(
          event: event,
          date: dateStr,
          color: Colors.grey,
          isRegistrationOpen: false,
          isPastEvent: true,
        );
      },
    );
  }

  Widget _buildEventCard({
    required Event event,
    required String date,
    required Color color,
    required bool isRegistrationOpen,
    bool isPastEvent = false,
  }) {
    final String title = event.name;
    final String description = event.description;
    final String? imageUrl = event.imagePath.isNotEmpty 
        ? event.imagePath 
        : (event.imagePaths.isNotEmpty ? event.imagePaths.first : null);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: imageUrl != null && imageUrl.isNotEmpty ? () => _showFullImage(imageUrl) : null,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    image: imageUrl != null && imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: imageUrl == null || imageUrl.isEmpty
                      ? Icon(Icons.event, color: color, size: 28)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildEventDetailRow(Icons.calendar_today, date),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // if (isPastEvent)
               if (event.srcfStatus.isNotEmpty) Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history, color: Colors.grey[700], size: 14),
                      const SizedBox(width: 4),
                      Text(
                        event.srcfStatus,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (event.registrationStage != null && event.registrationStage!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade400, width: 0.5),
                  ),
                  child: Text(
                    event.registrationStage!,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
          // Programme Details (Venue, Time, Food, Transport, Last Confirm Date)
          if (event.venue != null && event.venue!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildCardInfoRow(Icons.location_on_outlined, 'Venue', event.venue!),
          ],
          if (event.arrivalAt != null || event.departureAt != null) ...[
            const SizedBox(height: 6),
            _buildCardInfoRow(
              Icons.access_time,
              'Timing',
              [
                if (event.arrivalAt != null) DateFormat('hh:mm a').format(event.arrivalAt!.toLocal()),
                if (event.departureAt != null) DateFormat('hh:mm a').format(event.departureAt!.toLocal()),
              ].join(' - '),
            ),
          ],
          if (event.foodArrangements != null) ...[
            Builder(
              builder: (context) {
                final meals = (event.foodArrangements?['included_meals'] as List?)
                        ?.map((e) => e.toString())
                        .toList() ??
                    [];
                final jain = event.foodArrangements?['jain_food_available'] == true;
                final preSunset = event.foodArrangements?['pre_sunset_meal_available'] == true;
                if (meals.isEmpty && !jain && !preSunset) return const SizedBox.shrink();
                final parts = <String>[
                  if (meals.isNotEmpty) meals.join(', '),
                  if (jain) 'Jain Food',
                  if (preSunset) 'Pre-Sunset Meal',
                ];
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _buildCardInfoRow(Icons.restaurant_outlined, 'Food', parts.join(' • ')),
                );
              },
            ),
          ],
          if (event.transportArrangements?['mode_label'] != null &&
              event.transportArrangements!['mode_label'].toString().isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildCardInfoRow(
              Icons.directions_bus_outlined,
              'Transport',
              event.transportArrangements!['mode_label'].toString(),
            ),
          ],
          if (event.lastConfirmationDate != null) ...[
            const SizedBox(height: 6),
            _buildCardInfoRow(
              Icons.event_available_outlined,
              'Confirm By',
              DateFormat('dd MMM yyyy').format(event.lastConfirmationDate!),
            ),
          ],
          if (event.coordinator?['name'] != null &&
              event.coordinator!['name'].toString().isNotEmpty) ...[
            const SizedBox(height: 6),
            _buildCardInfoRow(
              Icons.person_outline,
              'Coordinator',
              '${event.coordinator!['name']}${event.coordinator?['contact'] != null ? ' (${event.coordinator!['contact']})' : ''}',
            ),
          ],
          if (!isPastEvent &&
              event.canShowActionButtons &&
              UserPermissions.current.canRegisterEvents &&
              !UserPermissions.current.isFamilyViewer) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildRSVPButton(
                  label: event.srcfStatus.isEmpty ? 'Accept' : 'Update',
                  icon: event.srcfStatus.isEmpty
                      ? Icons.check_circle_outline
                      : Icons.edit_outlined,
                  color: Colors.green,
                  onPressed: () => _showRSVPDialog(
                    event: event,
                    status: 'accepted',
                    themeColor: Colors.green,
                  ),
                ),
                _buildRSVPButton(
                  label: 'Decline',
                  icon: Icons.cancel_outlined,
                  color: Colors.red,
                  onPressed: () => _showRSVPDialog(
                    event: event,
                    status: 'declined',
                    themeColor: Colors.red,
                  ),
                ),
              ],
            ),
          ] else if (event.srcfStatus.isEmpty && !isPastEvent && !event.canShowActionButtons) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 16, color: Colors.deepOrange),
                  SizedBox(width: 8),
                  Text(
                    'Registration has ended',
                    style: TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showRSVPDialog({
    required Event event,
    required String status,
    required Color themeColor,
  }) async {
    final eventId = event.id.toString();
    final food = event.foodArrangements ?? {};
    final avail = event.availableOptions ?? {};
    final showBreakfast = (avail['breakfast'] ?? food['breakfast']) == true;
    final showLunch = (avail['lunch'] ?? food['lunch']) == true;
    final showSnacks = (avail['snacks'] ?? food['snacks']) == true;
    final showDinner = (avail['dinner'] ?? food['dinner']) == true;
    final showJain = (avail['jain_food'] ?? food['jain_food_available']) == true;
    final showPreSunset =
        (avail['pre_sunset_meal'] ?? food['pre_sunset_meal_available']) == true;

    final rawTransportOptions =
        (avail['transport_choices'] as List?) ??
            (event.transportArrangements?['options'] as List?) ??
            [];
    final transportOptions = rawTransportOptions
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final transportMode =
        (event.transportArrangements?['mode'] ?? 'both').toString().toLowerCase();
    final showTransport =
        (transportMode != 'none' && transportMode.isNotEmpty) ||
            transportOptions.isNotEmpty;
    final defaultTransportPref = transportOptions.isNotEmpty
        ? (transportOptions.first['mode'] ?? 'mmlp').toString()
        : (transportMode == 'self' ? 'self' : 'mmlp');
    final defaultTransportKey = transportOptions.isNotEmpty
        ? (transportOptions.first['key'] ?? defaultTransportPref).toString()
        : defaultTransportPref;

    final isPaid = event.payment?['is_paid'] == true &&
        UserPermissions.current.canMakePayments;

    final profileState = ref.read(profileNotifierProvider);
    final profile = profileState.profile;
    final familyMembers = profileState.familyMember ?? [];

    final List<Map<String, dynamic>> attendees = [];
    if (profile != null) {
      attendees.add({
        'id': profile.id,
        'is_self': true,
        'name': profile.name,
        'mobile': profile.mobile,
        'attending': true,
        'person_type': 'adult',
        'breakfast': showBreakfast,
        'lunch': showLunch,
        'snacks': showSnacks,
        'dinner': showDinner,
        'jain_food': false,
        'pre_sunset_meal': false,
        'transport_preference': defaultTransportPref,
        'transport_option_key': defaultTransportKey,
      });
    }
    for (final fm in familyMembers) {
      attendees.add({
        'id': fm.id,
        'is_self': false,
        'name': fm.name,
        'mobile': fm.mobile ?? '',
        'attending': true,
        'person_type': 'adult',
        'breakfast': showBreakfast,
        'lunch': showLunch,
        'snacks': showSnacks,
        'dinner': showDinner,
        'jain_food': false,
        'pre_sunset_meal': false,
        'transport_preference': defaultTransportPref,
        'transport_option_key': defaultTransportKey,
      });
    }

    String note = "";
    String paymentReference = "";
    final state = ref.watch(eventsNotifierProvider);
    final bool isAccepting = status == 'accepted';

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: MMPApp.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                top: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        Text(
                          'RSVP: ${status.toUpperCase()}',
                          style: const TextStyle(
                            color: MMPApp.maroon,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (isAccepting) ...[
                          const Text(
                            'Attendees',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (attendees.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'No profile or family members found.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          else
                            ...attendees.map((att) {
                              final isAttending = att['attending'] == true;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isAttending
                                        ? MMPApp.maroon.withValues(alpha: 0.4)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: isAttending,
                                          activeColor: MMPApp.maroon,
                                          onChanged: (val) => setSheetState(
                                            () => att['attending'] = val ?? false,
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${att['name']}${att['is_self'] == true ? ' (Self)' : ''}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              if ((att['mobile'] as String)
                                                  .isNotEmpty)
                                                Text(
                                                  att['mobile'],
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (isAttending) ...[
                                      const Divider(height: 12),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          if (showBreakfast)
                                            FilterChip(
                                              label: const Text('Breakfast',
                                                  style: TextStyle(fontSize: 11)),
                                              selected: att['breakfast'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['breakfast'] = v),
                                            ),
                                          if (showLunch)
                                            FilterChip(
                                              label: const Text('Lunch',
                                                  style: TextStyle(fontSize: 11)),
                                              selected: att['lunch'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['lunch'] = v),
                                            ),
                                          if (showSnacks)
                                            FilterChip(
                                              label: const Text('Snacks',
                                                  style: TextStyle(fontSize: 11)),
                                              selected: att['snacks'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['snacks'] = v),
                                            ),
                                          if (showDinner)
                                            FilterChip(
                                              label: const Text('Dinner',
                                                  style: TextStyle(fontSize: 11)),
                                              selected: att['dinner'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['dinner'] = v),
                                            ),
                                          if (showJain)
                                            FilterChip(
                                              label: const Text('Jain Food',
                                                  style: TextStyle(fontSize: 11)),
                                              selected: att['jain_food'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['jain_food'] = v),
                                            ),
                                          if (showPreSunset)
                                            FilterChip(
                                              label: const Text('Pre-Sunset',
                                                  style: TextStyle(fontSize: 11)),
                                              selected:
                                                  att['pre_sunset_meal'] == true,
                                              onSelected: (v) => setSheetState(
                                                  () => att['pre_sunset_meal'] = v),
                                            ),
                                        ],
                                      ),
                                      if (showTransport) ...[
                                        const SizedBox(height: 8),
                                        DropdownButtonFormField<String>(
                                          initialValue:
                                              att['transport_option_key']
                                                  .toString(),
                                          decoration: InputDecoration(
                                            labelText: 'Transport',
                                            isDense: true,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          items: transportOptions.isNotEmpty
                                              ? transportOptions
                                                  .map(
                                                    (opt) =>
                                                        DropdownMenuItem<String>(
                                                      value: opt['key']
                                                          .toString(),
                                                      child: Text(
                                                        (opt['label'] ??
                                                                opt['key'])
                                                            .toString(),
                                                        style: const TextStyle(
                                                            fontSize: 13),
                                                      ),
                                                    ),
                                                  )
                                                  .toList()
                                              : const [
                                                  DropdownMenuItem(
                                                    value: 'mmlp',
                                                    child: Text('MMLP'),
                                                  ),
                                                  DropdownMenuItem(
                                                    value: 'self',
                                                    child: Text('Self'),
                                                  ),
                                                ],
                                          onChanged: (val) {
                                            if (val == null) return;
                                            setSheetState(() {
                                              att['transport_option_key'] = val;
                                              if (transportOptions.isNotEmpty) {
                                                final matched = transportOptions
                                                    .firstWhere(
                                                  (o) =>
                                                      o['key'].toString() == val,
                                                  orElse: () => {},
                                                );
                                                att['transport_preference'] =
                                                    (matched['mode'] ?? val)
                                                        .toString();
                                              } else {
                                                att['transport_preference'] =
                                                    val;
                                              }
                                            });
                                          },
                                        ),
                                      ],
                                    ],
                                  ],
                                ),
                              );
                            }),
                          if (isPaid) ...[
                            const SizedBox(height: 10),
                            TextField(
                              decoration: InputDecoration(
                                labelText: 'Payment Reference (e.g. UTR...)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: themeColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              onChanged: (value) => paymentReference = value,
                            ),
                          ],
                          const SizedBox(height: 10),
                        ],
                        TextField(
                          decoration: InputDecoration(
                            labelText: 'Notes (Optional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: MMPApp.maroon, width: 2),
                            ),
                          ),
                          maxLines: 2,
                          onChanged: (value) => note = value,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: MMPApp.maroon,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: state.isSaving
                                    ? null
                                    : () {
                                        if (isAccepting) {
                                          final Map<String, dynamic> data = {
                                            "status": status,
                                            "attendees": attendees,
                                            if (isPaid)
                                              "payment_reference":
                                                  paymentReference.trim(),
                                            "notes": note.trim(),
                                          };
                                          ref
                                              .read(eventsNotifierProvider
                                                  .notifier)
                                              .updateRSVP(eventId, data);
                                        } else {
                                          ref
                                              .read(eventsNotifierProvider
                                                  .notifier)
                                              .cancelEventProgramme(
                                                int.tryParse(eventId) ?? 0,
                                                note.trim(),
                                              );
                                        }
                                        Navigator.pop(context);
                                      },
                                child: state.isSaving
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Submit',
                                        style: TextStyle(color: Colors.white),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCounterRow({
    required String label,
    required int value,
    required ValueChanged<int?> onChanged
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButton<int>(
              value: value,
              underline: const SizedBox(),
              items: List.generate(11, (i) => i)
                  .map((e) => DropdownMenuItem(value: e, child: Text("$e")))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildCardInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: MMPApp.maroon),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRSVPButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
