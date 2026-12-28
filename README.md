# Deep Space Social App

🇬🇧 English · 🇵🇱 [Polski](README.pl.md) · 🇩🇪 [Deutsch](README.de.md)

[![CI](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml)

> ▶️ **[Open the live demo](https://techniksawery.github.io/deep-space-social-app/)**
>
> Click the demo account button. It is the same app, with sample data instead of Supabase; changes stay in your browser.

![Post list in the demo](demo/ekran.png)

A social app written in Flutter, with a space-themed, frosted-glass interface. Supabase provides the database, sign-in, photo storage and live updates.

## Features

- **Accounts:** sign-up and login, nickname, avatar, password change
- **Posts** with a title, description, icon, colour and an optional photo
- **Deleting by swipe**, with confirmation and only for your own posts
- **Likes** with a counter that updates live
- **Live feed:** new posts appear without refreshing
- **Two languages** (Polish and English), a light and a dark theme

## Stack

Flutter and Dart, Supabase (PostgreSQL, Auth, Storage, Realtime), GitHub Actions.

## Running

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run              # connected phone or emulator
flutter run -d chrome    # browser
```

To use your own Supabase project:

1. Run [`supabase/schema.sql`](supabase/schema.sql) in the SQL editor. It creates the `posts` and `likes` tables, RLS policies (everyone changes only their own data), Realtime and the photo bucket.
2. Pass your project's address and public key:

```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Tests and demo

```bash
flutter test --dart-define=DEMO=true
flutter run -d chrome --dart-define=DEMO=true
```

The tests click through the real screens: login, adding, deleting and liking posts, settings and changing the language. CI runs them on every pull request and builds the web and Android versions.

## Structure of `lib/`

| Folder | Contents |
|---|---|
| `screens/` | login, sign-up, post list, profile, settings |
| `widgets/` | post card, dialogs, background |
| `services/` | `SupabaseService`: account, posts, photos, likes |
| `demo/` | stand-in for Supabase and the demo frame |
| `l10n/` | Polish and English translations |

## Author

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
