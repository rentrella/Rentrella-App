import 'package:go_router/go_router.dart';
import 'package:rentrella/feature/home/presentation/screens/home_screen.dart';
import 'package:rentrella/feature/home/presentation/widgets/home_scope.dart';

import 'package:rentrella/feature/inquiry/data/models/history_entry.dart';
import 'package:rentrella/feature/inquiry/presentation/screens/inquiry_history_screen.dart';
import 'package:rentrella/feature/my_page/presentation/screens/my_page_screen.dart';
import 'package:rentrella/feature/my_page/presentation/screens/notification_screen.dart';

import 'app_route.dart';

class MainRoute extends GoRoute {
  MainRoute()
    : super(
        path: AppRoutes.main.path,
        redirect: (context, state) {
          if (state.uri.path == AppRoutes.main.path) {
            return AppRoutes.home.fullPath;
          }
          return null;
        },
        routes: [
          ShellRoute(
            builder: (context, state, child) => HomeScope(child: child),
            routes: [
              GoRoute(
                path: AppRoutes.home.path,
                name: AppRoutes.home.name,
                builder: (context, state) => const HomeScreen(),
              ),

              GoRoute(
                path: AppRoutes.inquiry.path,
                name: AppRoutes.inquiry.name,
                builder: (context, state) => InquiryHistoryScreen(
                  focus: HistoryFocus.fromQuery(state.uri.queryParameters),
                ),
              ),
              GoRoute(
                path: AppRoutes.accountAndSetting.path,
                name: AppRoutes.accountAndSetting.name,
                builder: (context, state) => const MyPageScreen(),
              ),
              GoRoute(
                path: AppRoutes.notificationHistory.path,
                name: AppRoutes.notificationHistory.name,
                builder: (context, state) => NotificationScreen(
                  focusId: int.tryParse(state.uri.queryParameters['id'] ?? ''),
                  focusLatest: state.uri.queryParameters['latest'] == '1',
                  focusMessage: state.uri.queryParameters['msg'],
                ),
              ),
            ],
          ),
        ],
      );
}
