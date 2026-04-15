import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jeton JWT Supabase (Bearer). `null` ou vide → pas d’en-tête ; sync API « best effort » ignorée.
final authTokenProvider = StateProvider<String?>((ref) => null);
