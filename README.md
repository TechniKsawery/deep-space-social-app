# 🚀 Deep Space Social App

[![CI](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml)

> ▶️ **[Otwórz demo w przeglądarce](https://techniksawery.github.io/deep-space-social-app/)**
>
> Kliknij „Wejdź na konto demo”. To ta sama aplikacja, tylko z przykładowymi danymi zamiast Supabase; zmiany zostają w Twojej przeglądarce.

![Lista postów w wersji demo](demo/ekran.png)

Nowoczesna aplikacja mobilna stworzona we **Flutterze**, charakteryzująca się futurystycznym interfejsem w stylu **Deep Space & Glassmorphism**. Aplikacja wykorzystuje **Supabase** jako kompleksowy backend (Baza Danych, Autoryzacja, Storage).

## ✨ Główne funkcje

* **Futurystyczny UI/UX**: Ciemny motyw (Dark Mode), efekt mrożonego szkła (Glassmorphism), neonowe akcenty i płynne animacje.
* **Autoryzacja Użytkowników**: Rejestracja i logowanie oparte na Supabase Auth.
* **Zarządzanie Postami (CRUD)**: 
  * Dodawanie nowych postów z tytułem, opisem, niestandardową ikoną i kolorem.
  * Możliwość dołączania zdjęć (Supabase Storage).
  * Przesuń, aby usunąć (Swipe-to-delete), z potwierdzeniem i tylko dla własnych postów.
  * Polubienia z licznikiem odświeżanym na żywo.
* **Real-time Feed**: Automatyczne odświeżanie listy postów dzięki strumieniom danych z Supabase (Realtime).
* **Profil i ustawienia**: Nick, awatar, zmiana hasła, jasny i ciemny motyw.
* **Wielojęzyczność**: Polski i angielski (Intl / .arb files).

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

## 🧪 Testy

```bash
flutter test --dart-define=DEMO=true
```

Testy klikają prawdziwe ekrany: logowanie, dodawanie, usuwanie i polubienia postów, ustawienia oraz zmianę języka. CI uruchamia je przy każdym pull requeście, a do tego buduje wersję webową i Android.

Demo można uruchomić też lokalnie:

```bash
flutter run -d chrome --dart-define=DEMO=true
```

## ⚙️ Konfiguracja Supabase (Dla developerów)

Aplikacja jest domyślnie podpięta pod bazę Supabase. Jeśli chcesz podpiąć własną instancję:

1. W panelu Supabase otwórz **SQL Editor** i uruchom [`supabase/schema.sql`](supabase/schema.sql). Skrypt tworzy tabele `posts` i `likes`, polityki RLS (każdy zmienia tylko swoje dane), Realtime oraz bucket `posts` na zdjęcia.
2. Uruchom aplikację z adresem i kluczem publicznym (anon) swojego projektu:
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://twoj-projekt.supabase.co --dart-define=SUPABASE_ANON_KEY=twoj-klucz-anon
   ```

## 🧩 Struktura `lib/`

| Folder | Zawartość |
| --- | --- |
| `screens/` | ekrany: logowanie, rejestracja, lista postów, profil, ustawienia |
| `widgets/` | karta posta, okna dialogowe, tło |
| `services/` | `SupabaseService`: konto, posty, zdjęcia, polubienia |
| `demo/` | zamiennik Supabase i ramka dla wersji demo |
| `l10n/` | tłumaczenia PL i EN |
