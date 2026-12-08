import 'package:flutter_test/flutter_test.dart';
import 'package:recipedia/services/recipe_service.dart';

void main() {
  group('RecipeService', () {
    test('getAllRecipes returns the seeded recipes', () async {
      final recipes = await RecipeService.getAllRecipes();
      expect(recipes.map((r) => r.id), containsAll(['1', '2', '3']));
    });

    test('getFeaturedRecipes returns at most three', () async {
      final recipes = await RecipeService.getFeaturedRecipes();
      expect(recipes.length, lessThanOrEqualTo(3));
      expect(recipes, isNotEmpty);
    });

    test('getRecipesByCategory only returns matching recipes', () async {
      final recipes = await RecipeService.getRecipesByCategory('Desserts');
      expect(recipes, isNotEmpty);
      expect(recipes.every((r) => r.categories.contains('Desserts')), true);
    });

    test('getRecipesByCategory returns nothing for an unknown category', () async {
      expect(await RecipeService.getRecipesByCategory('Nope'), isEmpty);
    });

    test('getRecipeById finds a recipe', () async {
      final recipe = await RecipeService.getRecipeById('1');
      expect(recipe?.title, 'Chocolate Chip Cookies');
    });

    test('getRecipeById returns null for an unknown id', () async {
      expect(await RecipeService.getRecipeById('missing'), isNull);
    });

    test('getAllCategories returns categories', () async {
      final categories = await RecipeService.getAllCategories();
      expect(categories.map((c) => c.id), contains('desserts'));
    });

    test('searchRecipes ignores case', () async {
      final recipes = await RecipeService.searchRecipes('CHOCOLATE');
      expect(recipes.map((r) => r.id), contains('1'));
    });

    test('searchRecipes matches ingredients', () async {
      final recipes = await RecipeService.searchRecipes('chocolate chips');
      expect(recipes.map((r) => r.id), contains('1'));
    });

    test('searchRecipes returns nothing when nothing matches', () async {
      expect(await RecipeService.searchRecipes('zzzzzz'), isEmpty);
    });

    test('getTrendingRecipes sorts by views descending', () async {
      final recipes = await RecipeService.getTrendingRecipes();
      for (var i = 1; i < recipes.length; i++) {
        expect(recipes[i - 1].views, greaterThanOrEqualTo(recipes[i].views));
      }
    });

    test('getRecentRecipes sorts by creation date descending', () async {
      final recipes = await RecipeService.getRecentRecipes();
      for (var i = 1; i < recipes.length; i++) {
        expect(
          recipes[i - 1].createdAt.isAfter(recipes[i].createdAt) ||
              recipes[i - 1].createdAt.isAtSameMomentAs(recipes[i].createdAt),
          true,
        );
      }
    });

    test('createRecipe assigns a new id and stores the recipe', () async {
      final template = (await RecipeService.getRecipeById('1'))!;
      final created = await RecipeService.createRecipe(template.copyWith(title: 'Brand New'));
      expect(created.id, isNot('1'));
      expect(created.title, 'Brand New');
      expect(await RecipeService.getRecipeById(created.id), isNotNull);
    });
  });
}
