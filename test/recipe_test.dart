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

    test('toRow uses snake case columns and omits server fields', () {
      final row = sample().toRow();
      expect(row['author_id'], 'u1');
      expect(row['prep_time'], 10);
      expect(row['cook_time'], 15);
      expect(row['is_published'], false);
      expect(row.containsKey('id'), false);
      expect(row.containsKey('created_at'), false);
      expect(row.containsKey('likes'), false);
    });

    test('fromRow reads columns and the joined profile', () {
      final recipe = Recipe.fromRow({
        'id': 'abc',
        'author_id': 'u1',
        'title': 'Pancakes',
        'description': 'Fluffy',
        'images': ['a.png'],
        'ingredients': ['flour'],
        'instructions': ['mix'],
        'prep_time': 10,
        'cook_time': 15,
        'servings': 4,
        'difficulty': 'Easy',
        'categories': ['Breakfast'],
        'tags': ['Vegetarian'],
        'is_published': true,
        'created_at': '2024-01-02T03:04:05+00:00',
        'updated_at': '2024-02-03T04:05:06+00:00',
        'profiles': {'display_name': 'Sam', 'profile_image_url': 'avatar.png'},
      });
      expect(recipe.id, 'abc');
      expect(recipe.authorId, 'u1');
      expect(recipe.authorName, 'Sam');
      expect(recipe.authorAvatar, 'avatar.png');
      expect(recipe.totalTime, 25);
      expect(recipe.createdAt.toUtc(), DateTime.utc(2024, 1, 2, 3, 4, 5));
    });

    test('fromRow applies defaults without a joined profile', () {
      final recipe = Recipe.fromRow({'id': 'abc'});
      expect(recipe.authorName, '');
      expect(recipe.authorAvatar, '');
      expect(recipe.servings, 1);
      expect(recipe.difficulty, 'Medium');
      expect(recipe.isPublished, true);
    });

    test('toRow and fromRow round trip the stored fields', () {
      final original = sample();
      final row = original.toRow()
        ..['id'] = original.id
        ..['created_at'] = original.createdAt.toIso8601String()
        ..['updated_at'] = original.updatedAt.toIso8601String();
      final copy = Recipe.fromRow(row);
      expect(copy.toRow(), original.toRow());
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
