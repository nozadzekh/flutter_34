import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../viewmodels/recipe_viewmodel.dart';
import '../models/recipe.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> with SingleTickerProviderStateMixin {
  final RecipeViewModel _viewModel = RecipeViewModel();
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _viewModel.getRecipes();
    _viewModel.addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    if (mounted) {
      if (!_viewModel.isLoading && _viewModel.recipes.isNotEmpty) {
        _controller.forward();
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasty Recipes', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
        centerTitle: true,
        backgroundColor: const Color(0xFFF5F5DC),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_viewModel.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.network(
              'https://raw.githubusercontent.com/xvrh/lottie-flutter/master/example/assets/Mobilo/A.json',
              height: 150,
            ),
            const SizedBox(height: 20),
            const Text('Chef is preparing the menu...', style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Color(0xFF8D6E63))),
          ],
        ),
      );
    }

    if (_viewModel.errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.network('https://assets10.lottiefiles.com/packages/lf20_ghp9m6.json', height: 150),
            Text('Error: ${_viewModel.errorMessage}'),
            ElevatedButton(
              onPressed: () => _viewModel.getRecipes(),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD7CCC8)),
              child: const Text('Retry', style: TextStyle(color: Color(0xFF5D4037))),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _viewModel.getRecipes(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _viewModel.recipes.length,
        itemBuilder: (context, index) {
          return FadeTransition(
            opacity: _controller.drive(CurveTween(curve: Interval((1 / _viewModel.recipes.length) * index, 1.0, curve: Curves.easeIn))),
            child: SlideTransition(
              position: _controller.drive(
                Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutQuart)),
              ),
              child: _buildRecipeCard(_viewModel.recipes[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      color: const Color(0xFFFFFDF5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RecipeDetailScreen(recipeId: recipe.id, initialRecipe: recipe)),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'recipe-image-${recipe.id}',
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: CachedNetworkImage(
                  imageUrl: recipe.image,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoBadge(Icons.timer, '${recipe.prepTimeMinutes + recipe.cookTimeMinutes}m', const Color(0xFF8D6E63)),
                      _infoBadge(Icons.star, '${recipe.rating}', const Color(0xFFC6A664)),
                      _infoBadge(Icons.local_fire_department, '${recipe.caloriesPerServing} cal', const Color(0xFFA1887F)),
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

  Widget _infoBadge(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF5D4037))),
      ],
    );
  }
}
