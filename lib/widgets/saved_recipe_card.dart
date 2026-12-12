import 'package:flutter/material.dart';

import '../models/recipe.dart';

class SavedRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onUnsave;

  const SavedRecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.onUnsave,
  });

  String get _subtitle => [recipe.category, recipe.areaOrAlcoholic]
      .where((part) => part.isNotEmpty)
      .join(' · ');

  Widget _image() {
    final placeholder = Container(
      color: Colors.grey.shade300,
      child: const Center(child: Icon(Icons.image_outlined, size: 36)),
    );
    if (recipe.imageUrl.isEmpty) return placeholder;
    return Image.network(
      recipe.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SizedBox(width: double.infinity, child: _image())),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.bookmark),
                        tooltip: 'Remove from saved',
                        visualDensity: VisualDensity.compact,
                        onPressed: onUnsave,
                      ),
                    ],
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