import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:recipe_management/models/recipe.dart';
import 'package:recipe_management/providers/api_service_provider.dart';
import 'package:recipe_management/providers/recipe_providers.dart';
import '../widgets/recipe_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _refreshRecipes() async {
    ref.invalidate(recipesProvider);
  }

  Future<void> _deleteRecipe(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete Recipe'),
            content: Text(
              'Are you sure you want to delete "${recipe.name ?? "this recipe"}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );

    if (confirmed == true && recipe.id != null) {
      try {
        await ref.read(apiServiceProvider).deleteRecipe(recipe.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '"${recipe.name ?? "Recipe"}" deleted successfully!',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
        _refreshRecipes();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete recipe: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsyncValue = ref.watch(recipesProvider);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Management', style: TextStyle(fontSize: 26)),
        centerTitle: true,
      ),
      body: recipesAsyncValue.when(
        data: (recipes) {
          if (recipes.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshRecipes,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: const Center(
                        child: Text(
                          'No recipes available. Pull to refresh or add one!',
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refreshRecipes,
            child: ListView.builder(
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/recipe-detail',
                      arguments: recipe.id,
                    );
                    if (result == true) {
                      _refreshRecipes();
                    }
                  },
                  onLongPress: () => _deleteRecipe(recipe),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) {
          return RefreshIndicator(
            onRefresh: _refreshRecipes,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Error: $err. Pull to refresh.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, '/add-recipe');
          if (result == true) {
            _refreshRecipes();
          }
        },
        tooltip: 'Add Recipe',
        backgroundColor: colorScheme.onPrimaryContainer,
        child: Icon(Icons.add, color: colorScheme.primaryContainer),
      ),
    );
  }
}
