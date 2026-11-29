import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';

/// Turns a Firestore error into a message a gym member can understand.
/// The full error is printed to the debug console for the developers.
String friendlyFirestoreMessage(Object error) {
  if (error is AppException) return error.message;
  debugPrint('Firestore error: $error');
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'You do not have permission to do this.';
      case 'unavailable':
        return 'You appear to be offline. Check your connection and try again.';
      case 'failed-precondition':
        // Usually a missing composite index; the console log has the link to create it.
        return 'The database is still being set up (missing index). Please try again later.';
      case 'not-found':
        return 'That record no longer exists.';
    }
  }
  return 'Something went wrong. Please try again.';
}

/// Runs a Firestore call and rethrows any error as an [AppException].
Future<T> guardFirestore<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    throw AppException(friendlyFirestoreMessage(e));
  }
}
