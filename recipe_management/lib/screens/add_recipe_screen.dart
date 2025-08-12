import 'package:flutter/material.dart';
import 'package:recipe_management/models/difficulty.dart';
import 'package:recipe_management/models/image_data.dart';
import 'package:recipe_management/models/ingredient.dart';
import 'package:recipe_management/models/recipe_step.dart';
import 'package:recipe_management/models/recipe.dart';
import 'package:recipe_management/models/category.dart';
import 'package:recipe_management/services/api_service.dart';

import 'package:recipe_management/widgets/image_picker_input.dart';
import 'package:recipe_management/widgets/recipe_step_input.dart';
import 'package:recipe_management/widgets/custom_card.dart';
import 'package:recipe_management/widgets/label_text.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  AddRecipeScreenState createState() => AddRecipeScreenState();
}

class AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  Recipe? _originalRecipe;
  List<Map<String, dynamic>> _stepsData = [];
  List<String> _recipeImagesData = [];

  List<Category> _categories = [];
  Category? _selectedCategory;
  Difficulty _selectedDifficulty = Difficulty.easy;

  @override
  void initState() {
    super.initState();
    _fetchCategories();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Recipe) {
        setState(() {
          _originalRecipe = args;
          _populateFormForEdit(args);
        });
      } else if (_categories.isNotEmpty && _selectedCategory == null) {
        _selectedCategory = _categories.first;
      }
    });
  }

  void _populateFormForEdit(Recipe recipeToEdit) {
    nameController.text = recipeToEdit.name ?? '';
    descriptionController.text = recipeToEdit.description ?? '';
    _selectedDifficulty = recipeToEdit.difficulty ?? Difficulty.easy;

    if (_categories.isNotEmpty && recipeToEdit.categoryName != null) {
      try {
        _selectedCategory = _categories.firstWhere(
          (category) => category.name == recipeToEdit.categoryName,
        );
      } catch (e) {
        _selectedCategory = _categories.first;
      }
    } else if (_categories.isNotEmpty) {
      _selectedCategory = _categories.first;
    } else {
      _selectedCategory = null;
    }

    _recipeImagesData =
        recipeToEdit.images
            ?.map((img) => img.data)
            .whereType<String>()
            .toList() ??
        <String>[];

    _stepsData =
        recipeToEdit.steps?.map((step) {
          return <String, dynamic>{
            'title': TextEditingController(text: step.title ?? ''),
            'description': TextEditingController(text: step.description ?? ''),
            'duration': TextEditingController(
              text: step.duration?.toString() ?? '0',
            ),
            'ingredients':
                step.ingredients
                    ?.map<Map<String, dynamic>>(
                      (ing) => {
                        'name': TextEditingController(text: ing.name ?? ''),
                        'quantity': TextEditingController(
                          text: ing.quantity ?? '',
                        ),
                      },
                    )
                    .toList() ??
                <Map<String, dynamic>>[],
            'images':
                step.images
                    ?.map((img) => img.data)
                    .whereType<String>()
                    .toList() ??
                <String>[],
          };
        }).toList() ??
        <Map<String, dynamic>>[];
  }

  Future<void> _fetchCategories() async {
    try {
      final fetchedCategories = await apiService.fetchCategories();
      if (mounted) {
        setState(() {
          _categories = fetchedCategories;
          if (_originalRecipe != null &&
              _originalRecipe!.categoryName != null &&
              _categories.isNotEmpty) {
            try {
              _selectedCategory = _categories.firstWhere(
                (category) => category.name == _originalRecipe!.categoryName,
              );
            } catch (e) {
              _selectedCategory = _categories.first;
            }
          } else if (_categories.isNotEmpty && _selectedCategory == null) {
            _selectedCategory = _categories.first;
          }
        });
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load categories: ${e.toString()}')),
        );
      }
    }
  }

  void _addRecipeImage(String base64Image) {
    setState(() => _recipeImagesData.add(base64Image));
  }

  void _removeRecipeImage(int index) {
    setState(() => _recipeImagesData.removeAt(index));
  }

  void _addStep() {
    setState(() {
      _stepsData.add({
        'title': TextEditingController(),
        'description': TextEditingController(),
        'duration': TextEditingController(),
        'ingredients': <Map<String, dynamic>>[],
        'images': <String>[],
      });
    });
  }

  void _disposeStepControllers(Map<String, dynamic> stepMap) {
    (stepMap['title'] as TextEditingController?)?.dispose();
    (stepMap['description'] as TextEditingController?)?.dispose();
    (stepMap['duration'] as TextEditingController?)?.dispose();
    final ingredients = stepMap['ingredients'] as List<Map<String, dynamic>>?;
    ingredients?.forEach((ing) {
      (ing['name'] as TextEditingController?)?.dispose();
      (ing['quantity'] as TextEditingController?)?.dispose();
    });
  }

  void _removeStep(int stepIndex) {
    setState(() {
      _disposeStepControllers(_stepsData[stepIndex]);
      _stepsData.removeAt(stepIndex);
    });
  }

  void _addIngredientToStep(int stepIndex) {
    setState(() {
      final ingredientsList =
          _stepsData[stepIndex]['ingredients'] as List<Map<String, dynamic>>;
      ingredientsList.add({
        'name': TextEditingController(),
        'quantity': TextEditingController(),
      });
    });
  }

  void _removeIngredientFromStep(int stepIndex, int ingredientIndex) {
    setState(() {
      final ingredientsList =
          _stepsData[stepIndex]['ingredients'] as List<Map<String, dynamic>>;
      final ingredientMap = ingredientsList.removeAt(ingredientIndex);
      (ingredientMap['name'] as TextEditingController?)?.dispose();
      (ingredientMap['quantity'] as TextEditingController?)?.dispose();
    });
  }

  void _addStepImage(int stepIndex, String base64Image) {
    setState(() {
      final imagesList = _stepsData[stepIndex]['images'] as List<String>;
      imagesList.add(base64Image);
    });
  }

  void _removeStepImage(int stepIndex, int imageIndex) {
    setState(() {
      final imagesList = _stepsData[stepIndex]['images'] as List<String>;
      imagesList.removeAt(imageIndex);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    for (var step in _stepsData) {
      _disposeStepControllers(step);
    }
    super.dispose();
  }

  Future<void> _submitRecipe() async {
    if (!_formKey.currentState!.validate()) {
      debugPrint('Form is invalid, please check the fields.');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill all required fields correctly.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final List<RecipeStep> stepObjects =
        _stepsData.asMap().entries.map((entry) {
          int idx = entry.key;
          Map<String, dynamic> stepMap = entry.value;
          return RecipeStep(
            title: (stepMap['title'] as TextEditingController).text,
            description: (stepMap['description'] as TextEditingController).text,
            order: idx + 1,
            duration:
                int.tryParse(
                  (stepMap['duration'] as TextEditingController).text.isEmpty
                      ? '0'
                      : (stepMap['duration'] as TextEditingController).text,
                ) ??
                0,
            ingredients:
                (stepMap['ingredients'] as List<Map<String, dynamic>>)
                    .map<Ingredient>((ing) {
                      return Ingredient(
                        name: (ing['name'] as TextEditingController).text,
                        quantity:
                            (ing['quantity'] as TextEditingController).text,
                      );
                    })
                    .toList(),
            images:
                (stepMap['images'] as List<String>)
                    .map<ImageData>((img) => ImageData(data: img))
                    .toList(),
          );
        }).toList();

    final recipeToSave = Recipe(
      id: _originalRecipe?.id,
      name: nameController.text.isEmpty ? null : nameController.text,
      categoryName: _selectedCategory?.name,
      difficulty: _selectedDifficulty,
      description:
          descriptionController.text.isEmpty
              ? null
              : descriptionController.text,
      steps: stepObjects,
      images: _recipeImagesData.map((img) => ImageData(data: img)).toList(),
    );

    try {
      String successMessage;
      if (_originalRecipe == null) {
        await apiService.addRecipe(recipeToSave);
        successMessage = 'Recipe added successfully!';
      } else {
        await apiService.updateRecipe(recipeToSave.id!, recipeToSave);
        successMessage = 'Recipe updated successfully!';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('Failed to save recipe: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save recipe: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = _originalRecipe != null;
    final String appBarTitle = isEditMode ? 'Edit Recipe' : 'Add Recipe';
    final String submitButtonText =
        isEditMode ? 'Update Recipe' : 'Submit Recipe';

    final bool canDeleteImages = !isEditMode;
    const bool allowInteractions = true;

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle, style: TextStyle(fontSize: 26)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recipe Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Recipe Title',
                        border: OutlineInputBorder(),
                      ),
                      validator:
                          (value) =>
                              value == null || value.isEmpty
                                  ? 'Please enter a recipe title'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<Category>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          _categories.map((category) {
                            return DropdownMenuItem<Category>(
                              value: category,
                              child: Text(category.name),
                            );
                          }).toList(),
                      onChanged:
                          (value) => setState(() => _selectedCategory = value),
                      validator:
                          (value) =>
                              value == null ? 'Please select a category' : null,
                      isExpanded: true,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<Difficulty>(
                      value: _selectedDifficulty,
                      decoration: const InputDecoration(
                        labelText: 'Difficulty',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          Difficulty.values.map((d) {
                            return DropdownMenuItem(
                              value: d,
                              child: Text(d.toReadableString()),
                            );
                          }).toList(),
                      onChanged:
                          (value) =>
                              setState(() => _selectedDifficulty = value!),
                      isExpanded: true,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Recipe Description (optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    LabelText(text: 'Recipe Images'),
                    const SizedBox(height: 8),
                    ImagePickerInput(
                      images: _recipeImagesData,
                      onImageAdded: _addRecipeImage,
                      onImageRemoved: _removeRecipeImage,
                      allowAddingImages: allowInteractions,
                      canDeleteImages: canDeleteImages,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recipe Steps',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_stepsData.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Text(
                            "No steps added yet. Click '+ Add Step' below.",
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _stepsData.length,
                      itemBuilder: (context, index) {
                        return RecipeStepInput(
                          key: ValueKey('step_$index'),
                          stepIndex: index,
                          stepData: _stepsData[index],
                          onRemoveStep: () => _removeStep(index),
                          onAddIngredient: _addIngredientToStep,
                          onRemoveIngredient: _removeIngredientFromStep,
                          onAddStepImage: _addStepImage,
                          onRemoveStepImage: _removeStepImage,
                          canDeleteImagesInStep: canDeleteImages,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('Add Step'),
                        onPressed: _addStep,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitRecipe,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        submitButtonText,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
