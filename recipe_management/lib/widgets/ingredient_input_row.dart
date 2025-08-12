import 'package:flutter/material.dart';

class IngredientInputRow extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final VoidCallback onRemove;
  final bool allowEditing;

  const IngredientInputRow({
    super.key,
    required this.nameController,
    required this.quantityController,
    required this.onRemove,
    this.allowEditing = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: nameController,
              readOnly: !allowEditing,
              decoration: const InputDecoration(
                labelText: 'Ingredient',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 10.0,
                  horizontal: 12.0,
                ),
              ),
              validator:
                  (value) => value == null || value.isEmpty ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: quantityController,
              readOnly: !allowEditing,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 10.0,
                  horizontal: 12.0,
                ),
              ),
              validator:
                  (value) => value == null || value.isEmpty ? 'Required' : null,
            ),
          ),
          if (allowEditing)
            Padding(
              padding: const EdgeInsets.only(left: 0.0, top: 4.0),
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.redAccent,
                ),
                iconSize: 28,
                onPressed: onRemove,
                tooltip: 'Remove Ingredient',
              ),
            ),
        ],
      ),
    );
  }
}
