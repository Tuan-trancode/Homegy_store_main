import 'package:flutter/material.dart';
import 'package:flutter_test_api/features/notifications/repositories/notification_repository.dart';
import 'package:flutter_test_api/features/notifications/screens/notification_view.dart';
import 'package:flutter_test_api/features/notifications/viewmodels/notification_viewmodel.dart';
import 'package:provider/provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NotificationViewModel(
        repository: context.read<NotificationRepository>(),
      )..loadNotifications(),
      child: const NotificationView(),
    );
  }
}
