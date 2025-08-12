import 'ingredient.dart';
import 'image_data.dart';

class RecipeStep {
  final int? id;
  final String? title;
  final String? description;
  final int? order;
  final int? duration;
  final List<Ingredient>? ingredients;
  final List<ImageData>? images;

  RecipeStep({
    this.id,
    this.title,
    this.description,
    this.order,
    this.duration,
    this.ingredients,
    this.images,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      order: json['order'],
      duration: json['duration'],
      ingredients:
          json['ingredients'] != null
              ? (json['ingredients'] as List)
                  .map((ingredient) => Ingredient.fromJson(ingredient))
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
      'id': id ?? 0, // Default to 0 for new steps
      'title': title,
      'description': description,
      'order': order ?? 1,
      'duration': duration,
      'ingredients':
          ingredients?.map((ingredient) => ingredient.toJson()).toList(),
      'images': images?.map((image) => image.toJson()).toList(),
    };

    // Exclude 'order' if it's null
    if (order != null) {
      json['order'] = order;
    }

    return json;
  }
}
