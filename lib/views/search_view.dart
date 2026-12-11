import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/messages.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/search_viewmodel.dart';
import '../widgets/recipe_card.dart';
import 'recipe_details_view.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _body(SearchViewModel vm) {
    if (vm.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => vm.search(_controller.text),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (vm.results.isEmpty) {
      return const Center(child: Text(Messages.noResults));
    }
    return ListView.separated(
      itemCount: vm.results.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = vm.results[index];
        return RecipeCard(
          recipe: recipe,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RecipeDetailsView(recipe: recipe),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SearchViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Explore recipes',
                      style:
                      TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Log out',
                    onPressed: () => context.read<AuthViewModel>().logout(),
                  ),
                ],
              ),
              const Text('Good food or Drinks starts with a little curiosity.'),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: vm.search,
                decoration: InputDecoration(
                  hintText: 'Search recipes or drinks',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      vm.search('');
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              if (vm.notice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    vm.notice!,
                    style: TextStyle(color: Colors.orange.shade800),
                  ),
                ),
              const SizedBox(height: 12),
              Expanded(child: _body(vm)),
            ],
          ),
        ),
      ),
    );
  }
}