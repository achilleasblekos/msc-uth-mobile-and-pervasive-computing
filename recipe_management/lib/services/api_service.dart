import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:recipe_management/models/category.dart';
import '../models/recipe.dart';

class ApiService {
  final String baseUrl = 'https://20250406recipesapi.azurewebsites.net/api';

  Exception _handleError(http.Response response, String operation) {
    String errorMessage =
        'Failed to $operation. Status Code: ${response.statusCode}.';
    if (response.body.isNotEmpty) {
      try {
        final errorBody = json.decode(response.body);
        if (errorBody is Map && errorBody.containsKey('message')) {
          errorMessage += ' Message: ${errorBody['message']}';
        } else if (errorBody is Map && errorBody.containsKey('title')) {
          errorMessage += ' Title: ${errorBody['title']}';
          if (errorBody.containsKey('errors')) {
            errorMessage += ' Errors: ${json.encode(errorBody['errors'])}';
          }
        } else {
          errorMessage += ' Body: ${response.body}';
        }
      } catch (e) {
        errorMessage += ' Body: ${response.body}';
      }
    }
    return Exception(errorMessage);
  }

  Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/Category'));

    if (response.statusCode == HttpStatus.ok) {
      try {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } catch (e) {
        throw Exception('Failed to parse categories: ${e.toString()}');
      }
    } else {
      throw _handleError(response, 'load categories');
    }
  }

  Future<List<Recipe>> fetchRecipes() async {
    final response = await http.get(Uri.parse('$baseUrl/Recipe'));

    if (response.statusCode == HttpStatus.ok) {
      try {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } catch (e) {
        throw Exception('Failed to parse recipes: ${e.toString()}');
      }
    } else {
      throw _handleError(response, 'load recipes');
    }
  }

  Future<Recipe> fetchRecipeById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/Recipe/$id'));

    if (response.statusCode == HttpStatus.ok) {
      try {
        return Recipe.fromJson(json.decode(response.body));
      } catch (e) {
        throw Exception('Failed to parse recipe with id $id: ${e.toString()}');
      }
    } else {
      throw _handleError(response, 'load recipe with id $id');
    }
  }

  Future<Recipe> addRecipe(Recipe recipe) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/Recipe'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(recipe.toJson()),
      );

      if (response.statusCode == HttpStatus.created) {
        try {
          return Recipe.fromJson(json.decode(response.body));
        } catch (e) {
          throw Exception(
            'Recipe added, but failed to parse response: ${e.toString()}',
          );
        }
      } else if (response.statusCode == HttpStatus.ok) {
        try {
          return Recipe.fromJson(json.decode(response.body));
        } catch (e) {
          throw Exception(
            'Recipe added (status 200), but failed to parse response: ${e.toString()}',
          );
        }
      } else {
        throw _handleError(response, 'add recipe');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error adding recipe: ${e.toString()}');
    }
  }

  Future<void> updateRecipe(int id, Recipe recipe) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/Recipe/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode(recipe.toJson()),
      );

      if (response.statusCode == HttpStatus.ok ||
          response.statusCode == HttpStatus.noContent) {
        return;
      } else {
        throw _handleError(response, 'update recipe with id $id');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error updating recipe with id $id: ${e.toString()}');
    }
  }

  Future<void> deleteRecipe(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/Recipe/$id'));

      if (response.statusCode == HttpStatus.ok ||
          response.statusCode == HttpStatus.noContent) {
        return;
      } else {
        throw _handleError(response, 'delete recipe with id $id');
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Error deleting recipe with id $id: ${e.toString()}');
    }
  }
}
