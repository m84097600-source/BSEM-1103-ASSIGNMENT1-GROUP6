import 'voltraka_exceptions.dart';
class Validators {
  static String requiredText(String value, String field, {int minimum = 2}) { final v = value.trim(); if (v.length < minimum) throw ValidationException('$field must contain at least $minimum characters.'); return v; }
  static String reference(String value) { final v = value.trim().toUpperCase(); if (!RegExp(r'^VLT-\d{4}-\d{6,}$').hasMatch(v)) throw ValidationException('Enter a valid reference, e.g. VLT-2026-000001.'); return v; }
  static bool yesNo(String value) { final v = value.trim().toLowerCase(); if (v == 'y' || v == 'yes') return true; if (v == 'n' || v == 'no') return false; throw ValidationException('Enter Y or N.'); }
}
