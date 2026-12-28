# Deep Space Social App

🇬🇧 [English](README.md) · 🇵🇱 [Polski](README.pl.md) · 🇩🇪 Deutsch

[![CI](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml)

> ▶️ **[Live-Demo öffnen](https://techniksawery.github.io/deep-space-social-app/)**
>
> Auf die Schaltfläche für das Demokonto klicken. Es ist dieselbe App, nur mit Beispieldaten statt Supabase; Änderungen bleiben im Browser. Die Oberfläche gibt es auf Polnisch und Englisch.

![Beitragsliste in der Demo](demo/ekran.png)

Eine Social-App in Flutter mit einer Weltraum-Oberfläche im Milchglas-Stil. Supabase liefert Datenbank, Anmeldung, Fotospeicher und Live-Aktualisierungen.

## Funktionen

- **Konten:** Registrierung und Anmeldung, Nickname, Avatar, Passwortänderung
- **Beiträge** mit Titel, Beschreibung, Symbol, Farbe und optionalem Foto
- **Löschen per Wischgeste**, mit Bestätigung und nur bei eigenen Beiträgen
- **Likes** mit live aktualisiertem Zähler
- **Live-Feed:** Neue Beiträge erscheinen ohne Neuladen
- **Zwei Sprachen** (Polnisch und Englisch), helles und dunkles Design

## Technologien

Flutter und Dart, Supabase (PostgreSQL, Auth, Storage, Realtime), GitHub Actions.

## Starten

Benötigt wird das [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run              # verbundenes Smartphone oder Emulator
flutter run -d chrome    # Browser
```

So wird ein eigenes Supabase-Projekt verbunden:

1. [`supabase/schema.sql`](supabase/schema.sql) im SQL-Editor ausführen. Das Skript legt die Tabellen `posts` und `likes`, RLS-Richtlinien (jeder ändert nur eigene Daten), Realtime und den Fotospeicher an.
2. Adresse und öffentlichen Schlüssel des Projekts angeben:

```bash
flutter run --dart-define=SUPABASE_URL=https://dein-projekt.supabase.co --dart-define=SUPABASE_ANON_KEY=dein-anon-schluessel
```

## Tests und Demo

```bash
flutter test --dart-define=DEMO=true
flutter run -d chrome --dart-define=DEMO=true
```

Die Tests klicken sich durch die echten Ansichten: Anmeldung, Anlegen, Löschen und Liken von Beiträgen, Einstellungen und Sprachwechsel. Die CI führt sie bei jedem Pull Request aus und baut die Web- und die Android-Version.

## Struktur von `lib/`

| Ordner | Inhalt |
|---|---|
| `screens/` | Anmeldung, Registrierung, Beitragsliste, Profil, Einstellungen |
| `widgets/` | Beitragskarte, Dialoge, Hintergrund |
| `services/` | `SupabaseService`: Konto, Beiträge, Fotos, Likes |
| `demo/` | Ersatz für Supabase und Rahmen der Demo |
| `l10n/` | Übersetzungen: Polnisch und Englisch |

## Autor

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
