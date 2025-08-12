import 'package:flutter/material.dart';
import '../models/recipe.dart';

class RecipeBottomBar extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onDelete;

  const RecipeBottomBar({
    super.key,
    required this.recipe,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.play_circle_fill),
            tooltip: 'Execute',
            color: colorScheme.onPrimaryContainer,
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/execute-recipe',
                arguments: recipe,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            color: colorScheme.onPrimaryContainer,
            onPressed: () {
              Navigator.pushNamed(context, '/add-recipe', arguments: recipe);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            color: colorScheme.onPrimaryContainer,
            onPressed: () {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: const Text('Delete Recipe'),
                      content: const Text(
                        'Are you sure you want to delete this recipe?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete();
                          },
                          child: const Text('Delete'),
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
}
