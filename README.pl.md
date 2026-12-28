# Deep Space Social App

🇬🇧 [English](README.md) · 🇵🇱 Polski · 🇩🇪 [Deutsch](README.de.md)

[![CI](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml/badge.svg)](https://github.com/TechniKsawery/deep-space-social-app/actions/workflows/ci.yml)

> ▶️ **[Otwórz demo w przeglądarce](https://techniksawery.github.io/deep-space-social-app/)**
>
> Kliknij „Wejdź na konto demo”. To ta sama aplikacja, tylko z przykładowymi danymi zamiast Supabase; zmiany zostają w Twojej przeglądarce.

![Lista postów w wersji demo](demo/ekran.png)

Aplikacja społecznościowa we Flutterze, z kosmicznym interfejsem w stylu mrożonego szkła. Supabase odpowiada za bazę danych, logowanie, zdjęcia i aktualizacje na żywo.

## Funkcje

- **Konta:** rejestracja i logowanie, nick, awatar, zmiana hasła
- **Posty** z tytułem, opisem, ikoną, kolorem i opcjonalnym zdjęciem
- **Usuwanie przesunięciem**, z potwierdzeniem i tylko dla własnych postów
- **Polubienia** z licznikiem odświeżanym na żywo
- **Lista na żywo:** nowe posty pojawiają się bez odświeżania
- **Dwa języki** (polski i angielski), jasny i ciemny motyw

## Technologie

Flutter i Dart, Supabase (PostgreSQL, Auth, Storage, Realtime), GitHub Actions.

## Uruchomienie

Potrzebny jest [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run              # podłączony telefon lub emulator
flutter run -d chrome    # przeglądarka
```

Aby podpiąć własny projekt Supabase:

1. Uruchom [`supabase/schema.sql`](supabase/schema.sql) w edytorze SQL. Skrypt tworzy tabele `posts` i `likes`, polityki RLS (każdy zmienia tylko swoje dane), Realtime oraz miejsce na zdjęcia.
2. Podaj adres i klucz publiczny swojego projektu:

```bash
flutter run --dart-define=SUPABASE_URL=https://twoj-projekt.supabase.co --dart-define=SUPABASE_ANON_KEY=twoj-klucz-anon
```

## Testy i demo

```bash
flutter test --dart-define=DEMO=true
flutter run -d chrome --dart-define=DEMO=true
```

Testy klikają prawdziwe ekrany: logowanie, dodawanie, usuwanie i polubienia postów, ustawienia oraz zmianę języka. CI uruchamia je przy każdym pull requeście i buduje wersję webową i Android.

## Struktura `lib/`

| Folder | Zawartość |
|---|---|
| `screens/` | logowanie, rejestracja, lista postów, profil, ustawienia |
| `widgets/` | karta posta, okna dialogowe, tło |
| `services/` | `SupabaseService`: konto, posty, zdjęcia, polubienia |
| `demo/` | zamiennik Supabase i ramka wersji demo |
| `l10n/` | tłumaczenia: polski i angielski |

## Autor

Ksawery Bloch, [@TechniKsawery](https://github.com/TechniKsawery)
