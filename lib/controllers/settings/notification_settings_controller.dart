import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/repository/notification_settings_repository.dart';
import 'package:onelook/data/repository/user_collection.dart';

/// Manages notification preferences state and persistence.
class NotificationSettingsController extends GetxController {
  final NotificationSettingsRepository _repository;
  final Future<void> Function(NotificationSettings)? _onChanged;

  /// Where the user's other phones find the settings.
  final UserCollection<NotificationSettings>? _cloud;
  StreamSubscription<Object?>? _following;

  final settings = const NotificationSettings().obs;

  NotificationSettingsController({
    NotificationSettingsRepository? repository,
    Future<void> Function(NotificationSettings)? onChanged,
    UserCollection<NotificationSettings>? cloud,
  })  : _repository = repository ?? NotificationSettingsRepository(),
        _onChanged = onChanged,
        _cloud = cloud;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    settings.value = await _repository.load();
  }

  @override
  void onClose() {
    unawaited(_following?.cancel());
    super.onClose();
  }

  /// Uses the settings of the user who just signed in, on all their phones.
  void follow() {
    unawaited(_following?.cancel());
    try {
      _following = _cloud?.watch().listen((saved) {
        final latest = saved.firstOrNull;
        if (latest != null && latest != settings.value) _keep(latest);
      }, onError: (Object e) => log('Loading the settings failed: $e'));
    } catch (e) {
      log('Loading the settings failed: $e');
    }
  }

  Future<void> _keep(NotificationSettings latest) async {
    settings.value = latest;
    try {
      await _repository.save(latest);
    } catch (e) {
      log('Keeping the settings on this phone failed: $e');
    }
  }

  /// Back to the defaults, for the next user of this phone.
  Future<void> reset() {
    unawaited(_following?.cancel());
    _following = null;
    return _keep(const NotificationSettings());
  }

  /// Applies [next] immediately, persists it, and invokes [onChanged].
  /// Rolls back to the previous value and shows an error snackbar if saving
  /// fails.
  Future<void> change(NotificationSettings next) async {
    final previous = settings.value;
    settings.value = next;
    try {
      await _repository.save(next);
      if (_onChanged != null) {
        await _onChanged(next);
      }
      _share(next);
    } catch (_) {
      settings.value = previous;
      Get.snackbar('Error', "Couldn't save your notification settings.");
    }
  }

  // Offline, this only completes once the phone is connected again.
  void _share(NotificationSettings next) {
    if (_following == null) return;
    unawaited(_cloud
        ?.save(NotificationSettings.documentId, next)
        .catchError((Object e) => log('Sharing the settings failed: $e')));
  }
}
