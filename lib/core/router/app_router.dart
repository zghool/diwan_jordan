import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin_main/add_hall_screen.dart';
import '../../features/admin_main/add_worker_screen.dart';
import '../../features/admin_main/admin_main_screen.dart';
import '../../features/admin_main/worker_management_screen.dart';
import '../../features/admin_sub/admin_sub_screen.dart';
import '../../features/admin_sub/create_event_screen.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/events/events_screen.dart';
import '../../features/events/event_details_screen.dart';
import '../../features/guest/hall_details_screen.dart';
import '../../features/guest/guest_home_screen.dart';
import '../../features/guest/halls_list_screen.dart';
import '../../features/guest/region_selection_screen.dart';
import '../../features/guest/sub_region_selection_screen.dart';
import '../../features/guest/service_directory_screen.dart';
import '../../features/halls/halls_screen.dart';
import '../../features/welcome/welcome_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => WelcomeScreen(
        showWelcome: state.uri.queryParameters['welcome'] == '1',
      ),
    ),
    GoRoute(path: '/auth', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/guest',
      builder: (context, state) => const RegionSelectionScreen(),
    ),
    GoRoute(
      path: '/guest/home/:govId/:subId',
      builder: (context, state) => GuestHomeScreen(
        governorateId: state.pathParameters['govId']!,
        subRegionId: state.pathParameters['subId']!,
      ),
    ),
    GoRoute(
      path: '/guest/services/:govId/:subId',
      builder: (context, state) => ServiceDirectoryScreen(
        governorateId: state.pathParameters['govId']!,
        subRegionId: state.pathParameters['subId']!,
      ),
    ),
    GoRoute(
      path: '/guest/regions/:govId',
      builder: (context, state) => SubRegionSelectionScreen(
        governorateId: state.pathParameters['govId']!,
      ),
    ),
    GoRoute(
      path: '/guest/regions/:govId/:subId',
      builder: (context, state) =>
          HallsListScreen(subRegionId: state.pathParameters['subId']!),
    ),
    GoRoute(
      path: '/guest/halls/:hallId',
      builder: (context, state) =>
          HallDetailsScreen(hallId: state.pathParameters['hallId']!),
    ),
    GoRoute(path: '/halls', builder: (context, state) => const HallsScreen()),
    GoRoute(path: '/events', builder: (context, state) => const EventsScreen()),
    GoRoute(
      path: '/events/:eventId',
      builder: (context, state) => EventDetailsScreen(
        eventId: state.pathParameters['eventId']!,
      ),
    ),
    GoRoute(
      path: '/admin/main/add-hall',
      builder: (context, state) => const AddHallScreen(),
    ),
    GoRoute(
      path: '/admin/main/halls/:hallId/edit',
      builder: (context, state) => EditHallRouteScreen(
        hallId: state.pathParameters['hallId']!,
      ),
    ),
    GoRoute(
      path: '/admin/main/workers/add',
      builder: (context, state) => const AddWorkerScreen(),
    ),
    GoRoute(
      path: '/admin/main/workers/:workerId/edit',
      builder: (context, state) => EditWorkerRouteScreen(
        workerId: state.pathParameters['workerId']!,
      ),
    ),
    GoRoute(
      path: '/admin/main/workers',
      builder: (context, state) => const WorkerManagementScreen(),
    ),
    GoRoute(
      path: '/admin/main',
      builder: (context, state) => const MainAdminHomeScreen(),
    ),
    GoRoute(path: '/admin', redirect: (context, state) => '/admin/main'),
    GoRoute(
      path: '/admin/sub/create-event',
      builder: (context, state) => const CreateEventScreen(),
    ),
    GoRoute(
      path: '/admin/sub',
      builder: (context, state) => const SubAdminHomeScreen(),
    ),
  ],
  errorBuilder: (context, state) =>
      const Scaffold(body: Center(child: Text('الصفحة غير موجودة'))),
);
