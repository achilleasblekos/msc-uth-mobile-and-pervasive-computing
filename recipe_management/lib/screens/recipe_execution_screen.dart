import 'package:flutter/material.dart';
import '../models/recipe.dart';
import 'dart:convert';

class RecipeExecutionScreen extends StatefulWidget {
  const RecipeExecutionScreen({super.key});

  @override
  RecipeExecutionScreenState createState() => RecipeExecutionScreenState();
}

class RecipeExecutionScreenState extends State<RecipeExecutionScreen> {
  int currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final recipe = ModalRoute.of(context)!.settings.arguments as Recipe;
    if (recipe.steps == null || recipe.steps!.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Recipe Execution', style: TextStyle(fontSize: 26)),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            'No steps available for this recipe.',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    final totalDuration =
        recipe.steps?.fold<int>(0, (sum, step) => sum + (step.duration ?? 0)) ??
        0;

    final completedDuration =
        recipe.steps
            ?.sublist(0, currentStep)
            .fold<int>(0, (sum, step) => sum + (step.duration ?? 0)) ??
        0;

    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Execution'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${((currentStep) / recipe.steps!.length * 100).toStringAsFixed(0)}% Complete (Steps)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            LinearProgressIndicator(
              value: (currentStep) / recipe.steps!.length,
              color: Colors.orange,
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 8),
            Text(
              '${((completedDuration / totalDuration) * 100).toStringAsFixed(0)}% Complete (Duration)',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            LinearProgressIndicator(
              value: totalDuration > 0 ? completedDuration / totalDuration : 0,
              color: Colors.orange,
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed:
                      currentStep > 0
                          ? () {
                            setState(() {
                              currentStep--;
                            });
                          }
                          : null,
                  child: const Text('← Previous Step'),
                ),
                ElevatedButton(
                  onPressed:
                      currentStep < recipe.steps!.length
                          ? () {
                            setState(() {
                              currentStep++;
                            });
                          }
                          : null,
                  child: const Text('Next Step →'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (currentStep < recipe.steps!.length)
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      recipe.steps![currentStep].title ?? 'No Title',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (recipe.steps![currentStep].images != null &&
                      recipe.steps![currentStep].images!.isNotEmpty)
                    SizedBox(
                      height: 200,
                      child: PageView(
                        children:
                            recipe.steps![currentStep].images!.map((image) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Image.memory(
                                  base64Decode(image.data!),
                                  fit: BoxFit.cover,
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        recipe.steps![currentStep].description ??
                            'No description available.',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      if (recipe.steps![currentStep].ingredients != null &&
                          recipe.steps![currentStep].ingredients!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'Ingredients for this step:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            ...recipe.steps![currentStep].ingredients!.map((
                              ingredient,
                            ) {
                              return Text(
                                '${ingredient.name} - ${ingredient.quantity}',
                                style: const TextStyle(fontSize: 16),
                                textAlign: TextAlign.center,
                              );
                            }),
                          ],
                        ),
                      const SizedBox(height: 16),
                      Text(
                        'Duration: ${recipe.steps![currentStep].duration ?? 0} minutes',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              )
            else
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Congratulations',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Image.asset('assets/images/congratulation.png'),
                    const SizedBox(height: 16),
                    const Text(
                      'Enjoy your meal',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
