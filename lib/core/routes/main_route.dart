import 'package:go_router/go_router.dart';
import 'package:rentrella/feature/home/presentation/screens/home_screen.dart';

import 'package:rentrella/feature/inquiry/presentation/screens/inquiry_history_screen.dart';
import 'package:rentrella/feature/loss_report/presentation/screens/loss_report_history_screen.dart';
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
          GoRoute(
            path: AppRoutes.home.path,
            name: AppRoutes.home.name,
            builder: (context, state) => const HomeScreen(),
          ),

          GoRoute(
            path: AppRoutes.inquiry.path,
            name: AppRoutes.inquiry.name,
            builder: (context, state) => const InquiryHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.lossReports.path,
            name: AppRoutes.lossReports.name,
            builder: (context, state) => const LossReportHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.accountAndSetting.path,
            name: AppRoutes.accountAndSetting.name,
            builder: (context, state) => const MyPageScreen(),
          ),
          GoRoute(
            path: AppRoutes.notificationHistory.path,
            name: AppRoutes.notificationHistory.name,
            builder: (context, state) => const NotificationScreen(),
          ),
        ],
      );
}
