import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe_management/services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});
