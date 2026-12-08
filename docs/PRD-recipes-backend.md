# PRD: Recipe persistence

Status: draft

## Problem

Accounts and profiles are stored in Supabase, but recipes are not. The feed, detail, and search screens read hardcoded mock data in `lib/services/recipe_service.dart`. The post screen validates its form and shows a confirmation, but nothing is saved. The favorites screen is a placeholder. A user can sign up but cannot keep anything they create or like.

## Goals

- A signed-in user can publish a recipe and see it in the feed after restarting the app.
- A signed-in user can favorite and unfavorite a recipe, and see their favorites.
- Recipes are readable by everyone and writable only by their author, enforced by row level security.
- `RecipeService` keeps its current method names so screens change as little as possible.

## Non-goals

- Comments, follows, and notifications.
- Image moderation.
- Offline sync.
- Replacing the experimental Rust crate.

## Data model

Proposed additions to `database_setup.sql`.

```sql
CREATE TABLE IF NOT EXISTS recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    images TEXT[] NOT NULL DEFAULT '{}',
    ingredients TEXT[] NOT NULL DEFAULT '{}',
    instructions TEXT[] NOT NULL DEFAULT '{}',
    prep_time INTEGER NOT NULL DEFAULT 0,
    cook_time INTEGER NOT NULL DEFAULT 0,
    servings INTEGER NOT NULL DEFAULT 1,
    difficulty TEXT NOT NULL DEFAULT 'Medium',
    categories TEXT[] NOT NULL DEFAULT '{}',
    tags TEXT[] NOT NULL DEFAULT '{}',
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS favorites (
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, recipe_id)
);
```

Row level security:

- `recipes`: anyone can select rows where `is_published` is true, and authors can select their own. Insert, update, and delete require `auth.uid() = author_id`.
- `favorites`: users can select, insert, and delete only their own rows.

Likes, views, and ratings stay out of this phase. The `Recipe` model already carries them, so they can be added later as counters or a separate table.

## App changes

- `RecipeService` reads from the `recipes` table through `supabase_flutter` and maps rows to `Recipe`. `Recipe.fromMap` and `toMap` need snake case column mapping, covered by unit tests.
- `post.dart` builds a `Recipe` from the form and calls `RecipeService.createRecipe`. It shows an error message when the call fails and clears the form only on success.
- `favorites.dart` loads the user's favorites and shows an empty state when there are none.
- A favorite toggle on the recipe card and detail screen calls new `RecipeService.favoriteRecipe` and `unfavoriteRecipe` methods.

## Milestones

1. Schema and policies in `database_setup.sql`, with a README note on how to apply them.
2. Read path: feed, detail, search, and categories read from Supabase. Mock data is kept as a seed script.
3. Write path: the post form saves recipes. Tracked in issue #7.
4. Favorites: toggle and list. Tracked in issue #6.

## Acceptance criteria

- A recipe posted by user A appears in user B's feed.
- User B cannot update or delete user A's recipe.
- Favoriting the same recipe twice leaves one row.
- Unauthenticated users can read published recipes but cannot write.
- `flutter analyze` and `flutter test` pass, and service tests cover the mapping and error paths.

## Risks and open questions

- The Supabase project URL and anon key are in `lib/main.dart`. The anon key is public by design, so row level security is the only protection and must be reviewed before release.
- Array columns are simple but make ingredient search a text scan. If search grows, move ingredients to their own table or add a generated search column.
- Recipe images need a storage bucket and upload flow similar to `avatars`. Decide whether that belongs in milestone 3 or a follow-up.
