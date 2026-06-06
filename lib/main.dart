import 'package:flutter/material.dart';
import 'screens/recipe_list_screen.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFF5F5DC),
        scaffoldBackgroundColor: const Color(0xFFFFFDF5),
        brightness: Brightness.light,
      ),
      home: const RecipeListScreen(),
    );
  }
}
