import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:recipedia/models/recipe.dart';
import 'package:recipedia/widgets/recipe_card.dart';

Recipe sample() {
  return Recipe(
    id: 'r1',
    title: 'Pancakes',
    description: 'Fluffy breakfast pancakes',
    authorId: 'u1',
    authorName: 'Sam Baker',
    authorAvatar: '',
    images: const [],
    ingredients: const ['flour'],
    instructions: const ['mix'],
    prepTime: 10,
    cookTime: 15,
    servings: 4,
    difficulty: 'Easy',
    categories: const ['Breakfast'],
    tags: const ['Vegetarian'],
    likes: 7,
    createdAt: DateTime.utc(2024, 1, 1),
    updatedAt: DateTime.utc(2024, 1, 1),
  );
}

Future<void> pumpCard(WidgetTester tester, Widget card) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: SingleChildScrollView(child: card))),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows title, description, difficulty and total time', (tester) async {
    await pumpCard(tester, RecipeCard(recipe: sample()));
    expect(find.text('Pancakes'), findsOneWidget);
    expect(find.text('Fluffy breakfast pancakes'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('25min'), findsOneWidget);
  });

  testWidgets('shows the author by default', (tester) async {
    await pumpCard(tester, RecipeCard(recipe: sample()));
    expect(find.text('Sam Baker'), findsOneWidget);
  });

  testWidgets('hides the author when showAuthor is false', (tester) async {
    await pumpCard(tester, RecipeCard(recipe: sample(), showAuthor: false));
    expect(find.text('Sam Baker'), findsNothing);
  });

  testWidgets('calls onTap when tapped', (tester) async {
    var taps = 0;
    await pumpCard(tester, RecipeCard(recipe: sample(), onTap: () => taps++));
    await tester.tap(find.text('Pancakes'));
    expect(taps, 1);
  });
}
