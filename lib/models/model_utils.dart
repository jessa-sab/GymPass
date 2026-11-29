import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads a Firestore Timestamp field as a DateTime.
/// A server timestamp that has not synced yet is null, so we fall back to [fallback].
DateTime readDate(Object? value, {DateTime? fallback}) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return fallback ?? DateTime.now();
}
