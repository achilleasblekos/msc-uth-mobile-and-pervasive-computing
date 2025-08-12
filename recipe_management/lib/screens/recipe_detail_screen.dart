import 'package:flutter/material.dart';
import 'package:recipe_management/models/difficulty.dart';
import 'package:recipe_management/widgets/custom_card.dart';
import 'package:recipe_management/widgets/image_card.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../widgets/recipe_bottom_bar.dart';
import '../widgets/info_row.dart';
import '../widgets/label_text.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key});

  @override
  RecipeDetailScreenState createState() => RecipeDetailScreenState();
}

class RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final ApiService apiService = ApiService();
  late Future<Recipe> recipeFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final recipeId = ModalRoute.of(context)!.settings.arguments as int;
    recipeFuture = apiService.fetchRecipeById(recipeId);
  }

  Future<void> deleteRecipe(int recipeId) async {
    try {
      await apiService.deleteRecipe(recipeId);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Recipe deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete recipe: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details', style: TextStyle(fontSize: 26)),
        centerTitle: true,
      ),
      body: FutureBuilder<Recipe>(
        future: recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No recipe details available.'));
          } else {
            final recipe = snapshot.data!;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'General Info',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            recipe.name ?? 'Unknown Recipe',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InfoRow(
                          label: 'Category',
                          value: recipe.categoryName ?? 'Unknown',
                        ),
                        InfoRow(
                          label: 'Difficulty',
                          value:
                              recipe.difficulty?.toReadableString() ??
                              'Unknown',
                        ),
                        InfoRow(
                          label: 'Description',
                          value:
                              recipe.description ?? 'No description available.',
                        ),
                        const SizedBox(height: 16),
                        if (recipe.images != null && recipe.images!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const LabelText(text: 'Images'),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 120,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: recipe.images!.length,
                                  itemBuilder: (context, index) {
                                    final image = recipe.images![index];
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: 12.0,
                                      ),
                                      child: ImageCard(
                                        base64: image.data,
                                        width: 120,
                                        height: 120,
                                        borderRadius: 8,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Steps',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recipe.steps?.length ?? 0,
                    itemBuilder: (context, index) {
                      final step = recipe.steps![index];
                      return CustomCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${step.order}: ${step.title}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              step.description ?? 'No description available.',
                              style: const TextStyle(fontSize: 18, height: 1.5),
                            ),
                            const SizedBox(height: 12),
                            if (step.images != null && step.images!.isNotEmpty)
                              SizedBox(
                                height: 120,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: step.images!.length,
                                  itemBuilder: (context, imageIndex) {
                                    final image = step.images![imageIndex];
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        right: 12.0,
                                      ),
                                      child: ImageCard(
                                        base64: image.data,
                                        width: 120,
                                        height: 120,
                                        borderRadius: 8,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 12),
                            if (step.ingredients != null &&
                                step.ingredients!.isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const LabelText(text: 'Ingredients'),
                                  ...step.ingredients!.map((ingredient) {
                                    return Text(
                                      '- ${ingredient.quantity} ${ingredient.name}',
                                      style: const TextStyle(fontSize: 18),
                                    );
                                  }),
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          }
        },
      ),
      bottomNavigationBar: FutureBuilder<Recipe>(
        future: recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData) {
            return RecipeBottomBar(
              recipe: snapshot.data!,
              onDelete: () => deleteRecipe(snapshot.data!.id!),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
