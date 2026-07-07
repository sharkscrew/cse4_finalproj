import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/dashboard_summary_model.dart';

class DashboardService {
  DashboardService(this._dio);

  final Dio _dio;

  Future<DashboardSummaryModel> getSummary() async {
    final response = await _dio.get(ApiConstants.dashboard);
    return DashboardSummaryModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
