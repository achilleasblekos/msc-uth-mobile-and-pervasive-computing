import 'recipe_step.dart';
import 'image_data.dart';
import 'difficulty.dart';

class Recipe {
  final int? id;
  final String? name;
  final String? categoryName;
  final Difficulty? difficulty;
  final String? description;
  final List<RecipeStep>? steps;
  final List<ImageData>? images;

  Recipe({
    this.id,
    this.name,
    this.categoryName,
    this.difficulty,
    this.description,
    this.steps,
    this.images,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      categoryName: json['categoryName'],
      difficulty:
          json['difficulty'] != null
              ? DifficultyExtension.fromInt(json['difficulty'])
              : null, // Handle null difficulty
      description: json['description'],
      steps:
          json['steps'] != null
              ? (json['steps'] as List)
                  .map((step) => RecipeStep.fromJson(step))
                  .toList()
              : null,
      images:
          json['images'] != null
              ? (json['images'] as List)
                  .map((image) => ImageData.fromJson(image))
                  .toList()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'name': name,
      'categoryName': categoryName,
      'difficulty': difficulty?.index, // Assuming difficulty is an enum
      'description': description,
      'steps': steps?.map((step) => step.toJson()).toList(),
      'images': images?.map((image) => image.toJson()).toList(),
    };

    // Exclude 'id' if it's null
    if (id != null) {
      json['id'] = id;
    }

    return json;
  }

  @override
  String toString() {
    return 'Recipe{id: $id, name: $name, categoryName: $categoryName, difficulty: $difficulty, description: $description, steps: $steps, images: $images}';
  }
}
