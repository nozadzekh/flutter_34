import 'package:dio/dio.dart';
import '../models/recipe.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));

  Future<List<Recipe>> fetchRecipes() async {
    try {
      final response = await _dio.get('/recipes');
      if (response.statusCode == 200) {
        final recipeResponse = RecipeResponse.fromJson(response.data);
        return recipeResponse.recipes;
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      throw Exception('Error fetching recipes: $e');
    }
  }

  Future<Recipe> fetchRecipeDetails(int id) async {
    try {
      final response = await _dio.get('/recipes/$id');
      if (response.statusCode == 200) {
        return Recipe.fromJson(response.data);
      } else {
        throw Exception('Failed to load recipe details');
      }
    } catch (e) {
      throw Exception('Error fetching recipe details: $e');
    }
  }
}
