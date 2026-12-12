import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../utils/messages.dart';
import '../viewmodels/saved_viewmodel.dart';
import '../widgets/saved_recipe_card.dart';
import 'recipe_details_view.dart';

class SavedView extends StatelessWidget {
  const SavedView({super.key});

  void _unsave(BuildContext context, SavedViewModel vm, Recipe recipe) {
    final messenger = ScaffoldMessenger.of(context);
    vm.unsave(recipe.key, (message) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    });
    messenger.showSnackBar(
      const SnackBar(content: Text(Messages.recipeRemoved)),
    );
  }

  Widget _body(BuildContext context, SavedViewModel vm) {
    if (vm.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null) {
      return Center(child: Text(vm.error!));
    }
    if (vm.recipes.isEmpty) {
      return const Center(
        child: Text(Messages.noSavedRecipes, textAlign: TextAlign.center),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: vm.recipes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final recipe = vm.recipes[index];
        return SavedRecipeCard(
          recipe: recipe,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RecipeDetailsView(recipe: recipe),
            ),
          ),
          onUnsave: () => _unsave(context, vm, recipe),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SavedViewModel>();
    final count = vm.recipes.length;
    final countText = count == 1 ? '1 saved recipe.' : '$count saved recipes.';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your little cookbook',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('$countText Plenty of delicious possibilities.'),
              const SizedBox(height: 20),
              Expanded(child: _body(context, vm)),
            ],
          ),
        ),
      ),
    );
  }
}