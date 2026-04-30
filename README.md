# 🚀 Deep Space Social App

Nowoczesna aplikacja mobilna stworzona we **Flutterze**, charakteryzująca się futurystycznym interfejsem w stylu **Deep Space & Glassmorphism**. Aplikacja wykorzystuje **Supabase** jako kompleksowy backend (Baza Danych, Autoryzacja, Storage).

## ✨ Główne funkcje

* **Futurystyczny UI/UX**: Ciemny motyw (Dark Mode), efekt mrożonego szkła (Glassmorphism), neonowe akcenty i płynne animacje.
* **Autoryzacja Użytkowników**: Rejestracja i logowanie oparte na Supabase Auth.
* **Zarządzanie Postami (CRUD)**: 
  * Dodawanie nowych postów z tytułem, opisem, niestandardową ikoną i kolorem.
  * Możliwość dołączania zdjęć (Supabase Storage).
  * Przesuń, aby usunąć (Swipe-to-delete).
* **Real-time Feed**: Automatyczne odświeżanie listy postów dzięki strumieniom danych z Supabase (Realtime).
* **Wielojęzyczność**: Wsparcie dla internacjonalizacji (Intl / .arb files).

## 🛠 Technologie

* **Frontend**: [Flutter](https://flutter.dev/) & Dart
* **Backend**: [Supabase](https://supabase.com/) (PostgreSQL, Auth, Storage)
* **Design System**: Niestandardowy motyw `AppTheme` (Deep Indigo, Fuchsia, Glassmorphism)

---

## 🚀 Uruchamianie projektu

Aby uruchomić aplikację na swoim komputerze, upewnij się, że masz zainstalowane [Flutter SDK](https://docs.flutter.dev/get-started/install) oraz odpowiednie środowisko (Android Studio / VS Code).

### 1. Pobieranie zależności
W terminalu, będąc w głównym folderze projektu (tam gdzie znajduje się plik `pubspec.yaml`), uruchom:
```bash
flutter pub get
```

### 2. Metody uruchamiania (wybierz jedną)

Aplikacja wspiera wiele platform. Poniżej znajdują się komendy do jej uruchomienia:

#### Opcja A: Android Emulator (Zalecane)
Najpierw upewnij się, że emulator jest włączony (np. Pixel 9 w Android Studio). Następnie wpisz:
```bash
flutter run
```
*Jeśli masz uruchomionych kilka urządzeń i chcesz wymusić konkretny emulator, użyj:*
```bash
flutter run -d emulator-5554
```

#### Opcja B: Google Chrome (Web)
Idealne do szybkiego testowania interfejsu (UI) bez włączania ciężkiego emulatora:
```bash
flutter run -d chrome
```

#### Opcja C: Aplikacja Windows (Desktop)
Szybka i natywna aplikacja okienkowa na Windowsa:
```bash
flutter run -d windows
```

#### Opcja D: Fizyczne urządzenie (Smartfon)
Podłącz swój telefon kablem USB (upewnij się, że masz włączone opcje programistyczne i debugowanie USB), a następnie:
```bash
flutter run
```

---

## ⚙️ Konfiguracja Supabase (Dla developerów)

Aplikacja jest domyślnie podpięta pod bazę Supabase. Jeśli chcesz podpiąć własną instancję:
1. Zmień `supabaseUrl` i `supabaseAnonKey` w pliku `lib/main.dart`.
2. Utwórz w Supabase tabelę `posts` (id, title, subtitle, iconCode, fontFamily, colorValue, authorId, authorEmail, imageUrl, createdAt).
3. Skonfiguruj **Supabase Storage** – utwórz publiczny bucket o nazwie `posts`.
4. (Opcjonalnie) Ustaw polityki RLS (Row Level Security), aby zabezpieczyć dane.
