import 'package:b_t_b/common/widgets/coachWidgets/coachAppBar.dart';
import 'package:b_t_b/common/widgets/customizedShapes/appBar.dart';
import 'package:b_t_b/features/personalization/screens/events/eventsScreen.dart';
import 'package:b_t_b/utils/constants/colorConstants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/widgets/commonWidgets/eventWidgets/eventDisplay/evenTypeChip.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/eventDisplay/eventCardWIdget.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/eventDisplay/eventEmptyStateWidget.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/eventDisplay/eventError.dart';
import '../../../../common/widgets/commonWidgets/eventWidgets/eventDisplay/eventHeader.dart';
import '../../../../features/authentication/controllers/eventController.dart';
import '../../../../features/personalization/controllers/userController.dart';
import '../../../../features/authentication/models/registrationModels/eventModel.dart';

class EventsDisplayScreen extends StatefulWidget {
  const EventsDisplayScreen({super.key});

  @override
  State<EventsDisplayScreen> createState() => _EventsDisplayScreenState();
}

class _EventsDisplayScreenState extends State<EventsDisplayScreen> {
  final eventController = Get.put(EventController());
  final userController = Get.put(UserController());

  @override
  void initState() {
    super.initState();
    // Initialize user info when screen loads
    eventController.initializeUserInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: const FootballerAppBar(title: 'Your Events'),
      backgroundColor: Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user events stream
            StreamBuilder<List<Event>>(
              stream: eventController.getUserEventsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return EventsHeader(
                    totalEvents: 0,
                    upcomingEvents: 0,
                  );
                }

                if (snapshot.hasError) {
                  return EventsHeader(
                    totalEvents: 0,
                    upcomingEvents: 0,
                  );
                }

                final userEvents = snapshot.data ?? [];
                final upcomingEvents = userEvents.where((event) =>
                    event.dateTime.isAfter(DateTime.now())).length;

                return EventsHeader(
                  totalEvents: userEvents.length,
                  upcomingEvents: upcomingEvents,
                );
              },
            ),
            const SizedBox(height: 20),

            // Events List with StreamBuilder
            Expanded(
              child: StreamBuilder<List<Event>>(
                stream: eventController.getUserEventsStream(),
                builder: (context, snapshot) {
                  print('📊 Snapshot state: ${snapshot.connectionState}');

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoadingState();
                  }

                  if (snapshot.hasError) {
                    print('❌ Error in events StreamBuilder: ${snapshot.error}');
                    return EventsErrorState(
                      error: 'Error loading your events',
                      onRetry: () {
                        // For StreamBuilder, we don't need refresh since it's real-time
                        setState(() {});
                      },
                    );
                  }

                  final userEvents = snapshot.data ?? [];
                  print('👤 Showing ${userEvents.length} events for user');

                  if (userEvents.isEmpty) {
                    return EventsEmptyState(
                      onCreateEvent: () => Get.toNamed('/events/create'),
                    );
                  }

                  return _buildEventsList(userEvents);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(()=>EventsScreen(),transition: Transition.downToUp),
        // backgroundColor: kColorConstants.klElevatedGrdClr1,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

// In your EventsDisplayScreen - simpler version
  Widget _buildEventsList(List<Event> events) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          // This will trigger the StreamBuilder to rebuild
        });
        await Future.delayed(const Duration(milliseconds: 1000));
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          final isUpcoming = event.dateTime.isAfter(DateTime.now());

          return EventCard(
            event: event,
            isUpcoming: isUpcoming,
            onTap: () => _showEventDetails(event),
            eventTypeChip: EventTypeChip(
              eventType: event.eventType,
              isUpcoming: isUpcoming,
              isActive: event.isActive,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: Colors.grey[300],
                      margin: const EdgeInsets.only(bottom: 8),
                    ),
                    Container(
                      width: 100,
                      height: 12,
                      color: Colors.grey[300],
                      margin: const EdgeInsets.only(bottom: 8),
                    ),
                    Container(
                      width: 150,
                      height: 12,
                      color: Colors.grey[300],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEventDetails(Event event) {
    print('📋 Event Details: ${event.title}');
  }
}