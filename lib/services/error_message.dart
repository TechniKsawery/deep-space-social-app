import 'package:nav_bars/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Zamienia wyjątek na tekst zrozumiały dla użytkownika.
String errorMessage(Object error, AppLocalizations l10n) {
  if (error is AuthException) {
    if (error.code == 'invalid_credentials') return l10n.invalidCredentials;
    return '${l10n.error}: ${error.message}';
  }
  if (error is PostgrestException) return '${l10n.error}: ${error.message}';
  if (error is StorageException) return '${l10n.error}: ${error.message}';
  return '${l10n.error}: $error';
}
