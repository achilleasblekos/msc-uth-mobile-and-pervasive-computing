import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recipe_management/widgets/image_picker_input.dart';
import 'package:recipe_management/widgets/ingredient_input_row.dart';
import 'package:recipe_management/widgets/label_text.dart';
import 'package:recipe_management/widgets/custom_card.dart';

class RecipeStepInput extends StatelessWidget {
  final int stepIndex;
  final Map<String, dynamic> stepData;
  final VoidCallback onRemoveStep;
  final Function(int stepIndex) onAddIngredient;
  final Function(int stepIndex, int ingredientIndex) onRemoveIngredient;
  final Function(int stepIndex, String base64Image) onAddStepImage;
  final Function(int stepIndex, int imageIndex) onRemoveStepImage;
  final bool canDeleteImagesInStep;

  const RecipeStepInput({
    super.key,
    required this.stepIndex,
    required this.stepData,
    required this.onRemoveStep,
    required this.onAddIngredient,
    required this.onRemoveIngredient,
    required this.onAddStepImage,
    required this.onRemoveStepImage,
    required this.canDeleteImagesInStep,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController titleController = stepData['title'];
    final TextEditingController descriptionController = stepData['description'];
    final TextEditingController durationController = stepData['duration'];
    final List<Map<String, dynamic>> ingredients =
        (stepData['ingredients'] as List?)?.cast<Map<String, dynamic>>() ??
        <Map<String, dynamic>>[];
    final List<String> images =
        (stepData['images'] as List?)?.cast<String>() ?? <String>[];

    const bool allowEditingStepFields = true;

    return CustomCard(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${stepIndex + 1}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Remove Step'),
                onPressed: onRemoveStep,
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: titleController,
            readOnly: !allowEditingStepFields,
            decoration: const InputDecoration(
              labelText: 'Step Title',
              border: OutlineInputBorder(),
            ),
            validator:
                (value) =>
                    value == null || value.isEmpty ? 'Title is required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: descriptionController,
            readOnly: !allowEditingStepFields,
            decoration: const InputDecoration(
              labelText: 'Step Description',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
            validator:
                (value) =>
                    value == null || value.isEmpty
                        ? 'Description is required'
                        : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: durationController,
            readOnly: !allowEditingStepFields,
            decoration: const InputDecoration(
              labelText: 'Duration (minutes)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Duration is required';
              if (int.tryParse(value) == null) return 'Invalid number';
              return null;
            },
          ),
          const SizedBox(height: 16),
          LabelText(text: 'Ingredients for this step'),
          if (ingredients.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'No ingredients added for this step.',
                style: TextStyle(fontSize: 14.5),
              ),
            ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ingredients.length,
            itemBuilder: (context, ingIndex) {
              final ingredientMap = ingredients[ingIndex];
              return IngredientInputRow(
                key: ValueKey('step_${stepIndex}_ing_$ingIndex'),
                nameController: ingredientMap['name'] as TextEditingController,
                quantityController:
                    ingredientMap['quantity'] as TextEditingController,
                onRemove: () => onRemoveIngredient(stepIndex, ingIndex),
                allowEditing: allowEditingStepFields,
              );
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Add Ingredient'),
              onPressed: () => onAddIngredient(stepIndex),
            ),
          ),
          const SizedBox(height: 16),
          LabelText(text: 'Images for this step'),
          const SizedBox(height: 8),
          ImagePickerInput(
            images: images,
            onImageAdded: (img) => onAddStepImage(stepIndex, img),
            onImageRemoved:
                (imgIndex) => onRemoveStepImage(stepIndex, imgIndex),
            allowAddingImages: allowEditingStepFields,
            canDeleteImages: canDeleteImagesInStep,
          ),
        ],
      ),
    );
  }
}
