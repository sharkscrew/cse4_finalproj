import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/dio_client.dart';
import '../models/dashboard_summary_model.dart';
import '../services/dashboard_service.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService(ref.watch(dioProvider));
});

final dashboardProvider = FutureProvider<DashboardSummaryModel>((ref) async {
  return ref.watch(dashboardServiceProvider).getSummary();
});
