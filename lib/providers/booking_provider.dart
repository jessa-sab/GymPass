import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../services/class_service.dart';

/// Book / cancel actions on the Classes screen. Tracks which class is busy
/// so only that card shows a spinner and its button cannot be tapped twice.
class BookingProvider extends ChangeNotifier {
  final ClassService _classService;

  BookingProvider(this._classService);

  final Set<String> _busyClassIds = {};

  bool isBusy(String classId) => _busyClassIds.contains(classId);

  /// Returns null on success, or a message to show.
  Future<String?> book(String classId, AppUser member) =>
      _run(classId, () => _classService.bookClass(classId: classId, member: member));

  Future<String?> cancel(String classId, String uid) =>
      _run(classId, () => _classService.cancelBooking(classId: classId, uid: uid));

  Future<String?> _run(String classId, Future<void> Function() action) async {
    if (_busyClassIds.contains(classId)) return null;
    _busyClassIds.add(classId);
    notifyListeners();
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    } finally {
      _busyClassIds.remove(classId);
      notifyListeners();
    }
  }
}
