import 'local_store.dart';

/// Version of what the box holds. Raise it when a stored shape changes in a way old
/// entries cannot be read; the next start then clears the box.
const storeSchema = 1;
const _schemaKey = 'schema';

/// Kept across a reset: they hold no station ids.
const _keptOnReset = {'location_prompt', 'precise_prompt', 'language'};

/// Clears the box when it was written with an older [storeSchema]. Everything except
/// the two prompt flags and the language is erased. Run it before any repository reads the box.
Future<void> migrateStore(LocalStore store) async {
  final schema = store.read<int>(_schemaKey) ?? 0;
  if (schema >= storeSchema) return;
  for (final key in store.keys.where((k) => !_keptOnReset.contains(k)).toList()) {
    await store.remove(key);
  }
  await store.write(_schemaKey, storeSchema);
}
