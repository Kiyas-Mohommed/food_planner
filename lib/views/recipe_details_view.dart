import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/link_service.dart';
import '../utils/messages.dart';
import '../viewmodels/recipe_viewmodel.dart';
import '../repositories/saved_recipes_repository.dart';
import '../repositories/shopping_repository.dart';
import 'items_view.dart';

class RecipeDetailsView extends StatelessWidget {
  final Recipe recipe;
  const RecipeDetailsView({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeViewModel(
        recipe,
        LinkService(),
        SavedRecipesRepository(),
        ShoppingRepository(),
      ),
      child: const _DetailsPage(),
    );
  }
}

class _DetailsPage extends StatelessWidget {
  const _DetailsPage();

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _watchVideo(BuildContext context) async {
    final opened = await context.read<RecipeViewModel>().watchVideo();
    if (!opened && context.mounted) {
      _showMessage(context, Messages.cantOpenYoutube);
    }
  }

  Future<void> _addToShopping(BuildContext context) async {
    final vm = context.read<RecipeViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final result = await vm.addToShopping(
          (message) => messenger.showSnackBar(SnackBar(content: Text(message))),
    );

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.alreadyExisted
              ? Messages.alreadyInShopping
              : Messages.addedToShopping,
        ),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => navigator.push(
            MaterialPageRoute(
              builder: (_) => ItemsView(
                listId: result.listId,
                listName: result.listName,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroImage(Recipe recipe) {
    final placeholder = Container(
      color: Colors.grey.shade300,
      child: const Center(child: Icon(Icons.image_outlined, size: 48)),
    );
    if (recipe.imageUrl.isEmpty) return placeholder;
    return Image.network(
      recipe.imageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.read<RecipeViewModel>().recipe;
    final tags = [
      recipe.type == RecipeType.meal ? 'Meal' : 'Drink',
      recipe.category,
      recipe.areaOrAlcoholic,
    ].where((tag) => tag.isNotEmpty).toList();
    final steps = recipe.steps;
    const heading = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe'),
        centerTitle: true,
        actions: const [_BookmarkButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(height: 220, child: _heroImage(recipe)),
          ),
          const SizedBox(height: 16),
          Text(
            'FRESH & FEEL-GOOD',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recipe.name,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tags.map((tag) => Chip(label: Text(tag))).toList(),
          ),
          if (recipe.ingredients.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ingredients', style: heading),
                TextButton(
                  onPressed: () => _addToShopping(context),
                  child: const Text(
                    '+ Add to Shopping',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final item in recipe.ingredients) _IngredientRow(item: item),
          ],
          if (steps.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('Instructions', style: heading),
            const SizedBox(height: 12),
            for (var i = 0; i < steps.length; i++)
              _StepRow(number: i + 1, text: steps[i]),
          ],
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: OutlinedButton.icon(
            onPressed: () => _watchVideo(context),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Watch Video'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              foregroundColor: Colors.black,
              side: const BorderSide(color: Colors.black87),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final Ingredient item;
  const _IngredientRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(item.name)),
          if (item.measure.isNotEmpty)
            Flexible(
              child: Text(
                item.measure,
                textAlign: TextAlign.right,
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int number;
  final String text;
  const _StepRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFF1F2937),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecipeViewModel>();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (vm.hasPendingWrites)
          const Tooltip(
            message: 'Waiting to sync',
            child: Icon(Icons.sync, size: 20),
          ),
        IconButton(
          tooltip: vm.isSaved ? 'Remove from saved' : 'Save recipe',
          icon: Icon(vm.isSaved ? Icons.bookmark : Icons.bookmark_border),
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);
            final wasSaved = vm.isSaved;
            vm.toggleSaved((message) {
              messenger.showSnackBar(SnackBar(content: Text(message)));
            });
            messenger.showSnackBar(SnackBar(
              content: Text(wasSaved ? Messages.recipeRemoved : Messages.recipeSaved),
            ));
          },
        ),
      ],
    );
  }
}