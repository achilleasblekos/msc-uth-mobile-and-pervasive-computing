import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe_management/models/recipe.dart';
import 'package:recipe_management/providers/api_service_provider.dart';

final recipesProvider = FutureProvider.autoDispose<List<Recipe>>((ref) async {
  //
  final apiService = ref.watch(apiServiceProvider);
  ref.watch(recipeListVersionProvider);
  return apiService.fetchRecipes();
});

final recipeListVersionProvider = StateProvider<int>((ref) => 0);
