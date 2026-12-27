/// Ustawienia podawane przy budowaniu, np. `--dart-define=SUPABASE_URL=...`.
class AppConfig {
  /// Wersja demo: dane przykładowe w pamięci przeglądarki, bez Supabase.
  static const bool isDemo = bool.fromEnvironment('DEMO');

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://phsmcvloulyiwusuffde.supabase.co',
  );

  /// Klucz publiczny (anon). Dostęp do danych ograniczają polityki RLS.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBoc21jdmxvdWx5aXd1c3VmZmRlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY5NDI3NDksImV4cCI6MjA5MjUxODc0OX0.MU4DZLswk0FVgLzyzTauKK3zFDcIYJXfNXyfieIVLnM',
  );
}
