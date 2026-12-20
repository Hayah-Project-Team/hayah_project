import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyNotificationReadService {
  String get _key =>
      'read_emergency_notifications_${FirebaseAuth.instance.currentUser?.uid ?? 'anonymous'}';

  Future<Set<String>> loadReadIds() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_key) ?? const <String>[]).toSet();
  }

  Future<void> markRead(Iterable<String> ids) async {
    final preferences = await SharedPreferences.getInstance();
    final readIds = (preferences.getStringList(_key) ?? const <String>[]).toSet();
    readIds.addAll(ids);
    await preferences.setStringList(_key, readIds.toList());
  }
}
