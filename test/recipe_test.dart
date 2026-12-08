import 'package:flutter_test/flutter_test.dart';
import 'package:recipedia/models/recipe.dart';

Recipe sample() {
  return Recipe(
    id: 'r1',
    title: 'Pancakes',
    description: 'Fluffy',
    authorId: 'u1',
    authorName: 'Sam',
    authorAvatar: 'avatar.png',
    images: ['a.png', 'b.png'],
    ingredients: ['flour', 'milk'],
    instructions: ['mix', 'cook'],
    prepTime: 10,
    cookTime: 15,
    servings: 4,
    difficulty: 'Easy',
    categories: ['Breakfast'],
    tags: ['Vegetarian'],
    rating: 4.5,
    ratingCount: 10,
    likes: 3,
    views: 40,
    createdAt: DateTime.utc(2024, 1, 2, 3, 4, 5),
    updatedAt: DateTime.utc(2024, 2, 3, 4, 5, 6),
    isPublished: false,
  );
}

void main() {
  group('Recipe', () {
    test('totalTime adds prep and cook time', () {
      expect(sample().totalTime, 25);
    });

    test('toMap and fromMap round trip', () {
      final original = sample();
      final copy = Recipe.fromMap(original.toMap());
      expect(copy.toMap(), original.toMap());
    });

    test('toMap writes dates as ISO strings', () {
      final map = sample().toMap();
      expect(map['createdAt'], '2024-01-02T03:04:05.000Z');
      expect(map['updatedAt'], '2024-02-03T04:05:06.000Z');
    });

    test('fromMap applies defaults for a map with only dates', () {
      final recipe = Recipe.fromMap({
        'createdAt': '2024-01-01T00:00:00.000Z',
        'updatedAt': '2024-01-01T00:00:00.000Z',
      });
      expect(recipe.id, '');
      expect(recipe.images, isEmpty);
      expect(recipe.servings, 1);
      expect(recipe.difficulty, 'Medium');
      expect(recipe.rating, 0.0);
      expect(recipe.isPublished, true);
    });

    test('fromMap accepts integer ratings', () {
      final map = sample().toMap()..['rating'] = 5;
      expect(Recipe.fromMap(map).rating, 5.0);
    });

    test('copyWith changes only the given fields', () {
      final original = sample();
      final changed = original.copyWith(title: 'Waffles', likes: 9);
      expect(changed.title, 'Waffles');
      expect(changed.likes, 9);
      expect(changed.id, original.id);
      expect(changed.ingredients, original.ingredients);
      expect(changed.isPublished, original.isPublished);
    });
  });
}
