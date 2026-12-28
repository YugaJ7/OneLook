import 'package:get/get.dart';
import 'package:onelook/data/models/notification_settings.dart';
import 'package:onelook/data/repository/notification_settings_repository.dart';

/// Manages notification preferences state and persistence.
class NotificationSettingsController extends GetxController {
  final NotificationSettingsRepository _repository;
  final Future<void> Function(NotificationSettings)? _onChanged;

  final settings = const NotificationSettings().obs;

  NotificationSettingsController({
    NotificationSettingsRepository? repository,
    Future<void> Function(NotificationSettings)? onChanged,
  })  : _repository = repository ?? NotificationSettingsRepository(),
        _onChanged = onChanged;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    settings.value = await _repository.load();
  }

  /// Back to the defaults, for the next user of this phone.
  Future<void> reset() => change(const NotificationSettings());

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
    } catch (_) {
      settings.value = previous;
      Get.snackbar('Error', "Couldn't save your notification settings.");
    }
  }
}
