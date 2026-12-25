import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

bool _firestoreConfigured = false;

/// Enables IndexedDB persistence with multi-tab support on Flutter Web while
/// gracefully falling back to single-tab or in-memory cache if storage is
/// blocked or unavailable (e.g., private browsing / restricted environments).
void configureFirestorePersistenceSafely() {
  if (_firestoreConfigured || Firebase.apps.isEmpty || !kIsWeb) return;
  _firestoreConfigured = true;

  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      webPersistentTabManager: WebPersistentMultipleTabManager(),
    );
    return;
  } catch (e) {
    debugPrint('Firestore multi-tab persistence fallback: $e');
  }

  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    return;
  } catch (e) {
    debugPrint('Firestore single-tab persistence fallback: $e');
  }

  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  } catch (e) {
    debugPrint('Firestore memory-cache fallback notice: $e');
  }
}

/// Attempts to read an immutable content-addressed document from the local
/// Firestore cache first, falling back seamlessly to network/default get().
Future<DocumentSnapshot<Map<String, dynamic>>> getDocCacheFirst(
  DocumentReference<Map<String, dynamic>> docRef,
) async {
  try {
    final cached = await docRef.get(const GetOptions(source: Source.cache));
    if (cached.exists && cached.data() != null) {
      return cached;
    }
  } catch (_) {
    // Cache miss or persistence disabled; fall back to default server get.
  }
  return docRef.get();
}
