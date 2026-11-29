import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/qr_payload.dart';
import '../models/app_user.dart';
import '../models/checkin.dart';
import '../models/membership.dart';
import '../services/checkin_service.dart';
import '../services/user_service.dart';

/// The steps of the staff Scan screen.
enum ScanStep { scanning, lookingUp, preview, checkingIn, success, error }

/// Drives the Scan screen: read QR -> show member -> confirm check-in.
class ScanProvider extends ChangeNotifier {
  final UserService _userService;
  final CheckinService _checkinService;

  ScanProvider(this._userService, this._checkinService);

  ScanStep _step = ScanStep.scanning;
  AppUser? _member;
  Membership? _membership;
  Checkin? _lastCheckin;
  DateTime? _checkedInAt;
  String? _error;

  ScanStep get step => _step;
  AppUser? get member => _member;
  Membership? get membership => _membership;
  Checkin? get lastCheckin => _lastCheckin;
  DateTime? get checkedInAt => _checkedInAt;
  String? get error => _error;

  /// Check-in is only allowed for members with an active plan.
  bool get canCheckIn =>
      _member != null && !_member!.isStaff && (_membership?.isActive ?? false);

  /// Called with the text from a scanned QR code.
  Future<void> lookUp(String rawCode) async {
    if (_step != ScanStep.scanning) return; // ignore repeat frames
    final uid = QrPayload.decode(rawCode);
    if (uid == null) {
      _fail('This is not a GymPass member QR code.');
      return;
    }
    _step = ScanStep.lookingUp;
    notifyListeners();
    try {
      final member = await _userService.getUser(uid);
      if (member == null) {
        _fail('No member found for this QR code.');
        return;
      }
      _member = member;
      _membership = await _userService.getMembership(uid);
      _lastCheckin = await _checkinService.getLastCheckin(uid);
      _step = ScanStep.preview;
      notifyListeners();
    } on AppException catch (e) {
      _fail(e.message);
    }
  }

  Future<void> confirmCheckin(AppUser staff) async {
    if (!canCheckIn || _step != ScanStep.preview) return;
    _step = ScanStep.checkingIn;
    notifyListeners();
    try {
      await _checkinService.recordCheckin(
          member: _member!, membership: _membership!, staff: staff);
      _checkedInAt = DateTime.now();
      _step = ScanStep.success;
      notifyListeners();
    } on AppException catch (e) {
      _fail(e.message);
    }
  }

  /// Back to the camera for the next member.
  void reset() {
    _step = ScanStep.scanning;
    _member = null;
    _membership = null;
    _lastCheckin = null;
    _checkedInAt = null;
    _error = null;
    notifyListeners();
  }

  void _fail(String message) {
    _error = message;
    _step = ScanStep.error;
    notifyListeners();
  }
}
