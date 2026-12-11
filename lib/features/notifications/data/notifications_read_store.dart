import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';

/// Local read-state for derived notifications. Read ids are
/// persisted on-device only (shared_preferences through
/// [CachingHelper]); there is no server-side read state today.
abstract class NotificationsReadStore {
  Set<String> readIds();
  Future<void> saveReadIds(Set<String> ids);
}

class CachingNotificationsReadStore implements NotificationsReadStore {
  const CachingNotificationsReadStore();

  @override
  Set<String> readIds() {
    if (!CachingHelper.isInitialized) return {};
    final stored = CachingHelper.getData<dynamic>(
      SharedPrefKeys.readNotificationIds,
    );
    if (stored is List) {
      return stored.map((e) => e.toString()).toSet();
    }
    return {};
  }

  @override
  Future<void> saveReadIds(Set<String> ids) async {
    // Keep the list bounded: only the most recent ids matter,
    // older orders no longer surface as notifications.
    final trimmed = ids.toList();
    final kept = trimmed.length > 200
        ? trimmed.sublist(trimmed.length - 200)
        : trimmed;
    await CachingHelper.setData(SharedPrefKeys.readNotificationIds, kept);
  }
}

/// In-memory store for tests.
class MemoryNotificationsReadStore implements NotificationsReadStore {
  MemoryNotificationsReadStore([Set<String>? initial]) : _ids = {...?initial};

  Set<String> _ids;

  @override
  Set<String> readIds() => {..._ids};

  @override
  Future<void> saveReadIds(Set<String> ids) async {
    _ids = {...ids};
  }
}
