import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../viewmodels/recipe_viewmodel.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;
  final Recipe initialRecipe;

  const RecipeDetailScreen({super.key, required this.recipeId, required this.initialRecipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final RecipeViewModel _viewModel = RecipeViewModel();
  bool _isExpanded = false; 

  @override
  void initState() {
    super.initState();
    _viewModel.getRecipeDetails(widget.recipeId);
    _viewModel.addListener(_onViewModelChanged);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _isExpanded = true);
    });
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _viewModel.selectedRecipe ?? widget.initialRecipe;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFFF5F5DC),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'recipe-image-${recipe.id}',
                child: CachedNetworkImage(
                  imageUrl: recipe.image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(seconds: 1),
                    opacity: _isExpanded ? 1.0 : 0.0,
                    child: Text(
                      recipe.name,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  if (_viewModel.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            height: 20, 
                            width: 20, 
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8D6E63))
                          ),
                          const SizedBox(width: 10),
                          Text("Updating details...", style: TextStyle(color: Color(0xFF8D6E63))),
                        ],
                      ),
                    ),

                  _buildInfoSection(recipe),
                  const SizedBox(height: 24),
                  
                  _buildSectionTitle('Ingredients'),
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    padding: EdgeInsets.only(left: _isExpanded ? 0 : 50),
                    child: Column(
                      children: recipe.ingredients.map((item) => _buildListItem(item)).toList(),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Instructions'),
                  const SizedBox(height: 8),
                  ...recipe.instructions.asMap().entries.map((entry) => _buildStepItem(entry.key + 1, entry.value)),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(Recipe recipe) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _infoChip(Icons.restaurant, recipe.cuisine, const Color(0xFF8D6E63)),
        _infoChip(Icons.bolt, recipe.difficulty, const Color(0xFFC6A664)),
        _infoChip(Icons.timer, '${recipe.prepTimeMinutes + recipe.cookTimeMinutes} min', const Color(0xFFA1887F)),
        _infoChip(Icons.local_fire_department, '${recipe.caloriesPerServing} cal', const Color(0xFFD7CCC8)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF8D6E63)),
    );
  }

  Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFFC6A664), size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, color: Color(0xFF5D4037)))),
        ],
      ),
    );
  }

  Widget _buildStepItem(int step, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: const Color(0xFF8D6E63),
            child: Text('$step', style: const TextStyle(fontSize: 12, color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, color: Color(0xFF5D4037)))),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label, style: const TextStyle(color: Color(0xFF5D4037))),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide.none,
    );
  }
}
