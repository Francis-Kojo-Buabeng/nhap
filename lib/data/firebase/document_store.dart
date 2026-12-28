import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';

/// Where to read from. There is no "either" option on purpose: a normal
/// Firestore read tries the server first, which is slow with a weak signal.
enum ReadFrom { cache, server }

/// One Firestore document, with every `Timestamp` changed to a [DateTime].
typedef StoredDocument = ({String id, Map<String, dynamic> data});

/// A document that may have changes the server has not accepted yet.
typedef WatchedDocument = ({StoredDocument document, bool isPending});

/// The few Firestore calls the repositories need, so tests can replace them.
///
/// Every read throws a [DataUnavailableException] when it cannot get an answer,
/// whether from no internet, no sign-in, or a used-up quota.
abstract interface class DocumentStore {
  /// Reads up to [limit] documents. A cache with nothing saved gives an empty
  /// list, not an error.
  ///
  /// With [newestFirstBy], sorts by that date field, and [before] then starts
  /// after a given date.
  Future<List<StoredDocument>> list(
    String collection, {
    required ReadFrom from,
    required int limit,
    String? newestFirstBy,
    DateTime? before,
  });

  /// Reads one document, or null if the server says it does not exist.
  Future<Map<String, dynamic>?> get(String path, {required ReadFrom from});

  /// Creates or replaces a document, with [serverTimeField] set by the server.
  ///
  /// Returns once the write is handed to Firestore, which saves it on the
  /// device and sends it when there is internet. [onAnswer] then hears whether
  /// the server accepted it.
  Future<void> set(
    String path,
    Map<String, dynamic> data, {
    required String serverTimeField,
    void Function({required bool isAccepted})? onAnswer,
  });

  /// Changes some fields of a document. Returns early, like [set].
  Future<void> update(String path, Map<String, dynamic> changes);

  /// Watches the first [limit] documents where [field] is [isEqualTo], with the
  /// highest [highestFirstBy] first. Emits saved data first, then every change,
  /// including the server accepting a write.
  Stream<List<WatchedDocument>> watch(
    String collection, {
    required String field,
    required String isEqualTo,
    required String highestFirstBy,
    required int limit,
  });
}

class FirestoreDocumentStore implements DocumentStore {
  const FirestoreDocumentStore(this._firestore);

  /// Null when Firebase could not start.
  final Future<FirebaseFirestore?> _firestore;

  // SOS waits for the cache, so give up quickly and use the bundled copy.
  static const _cacheLimit = Duration(seconds: 3);
  static const _serverLimit = Duration(seconds: 15);

  @override
  Future<List<StoredDocument>> list(
    String collection, {
    required ReadFrom from,
    required int limit,
    String? newestFirstBy,
    DateTime? before,
  }) => _read(from, (firestore, options) async {
    Query<Map<String, dynamic>> query = firestore.collection(collection);
    if (newestFirstBy != null) {
      query = query.orderBy(newestFirstBy, descending: true);
      if (before != null) {
        query = query.startAfter([Timestamp.fromDate(before)]);
      }
    }
    final snapshot = await query.limit(limit).get(options);
    return [
      for (final document in snapshot.docs)
        (id: document.id, data: datesFromTimestamps(document.data())),
    ];
  });

  @override
  Future<Map<String, dynamic>?> get(String path, {required ReadFrom from}) =>
      _read(from, (firestore, options) async {
        final data = (await firestore.doc(path).get(options)).data();
        return data == null ? null : datesFromTimestamps(data);
      });

  @override
  Future<void> set(
    String path,
    Map<String, dynamic> data, {
    required String serverTimeField,
    void Function({required bool isAccepted})? onAnswer,
  }) => _write(
    path,
    (document) =>
        document.set({...data, serverTimeField: FieldValue.serverTimestamp()}),
    onAnswer,
  );

  @override
  Future<void> update(String path, Map<String, dynamic> changes) =>
      _write(path, (document) => document.update(changes), null);

  Future<void> _write(
    String path,
    Future<void> Function(DocumentReference<Map<String, dynamic>>) write,
    void Function({required bool isAccepted})? onAnswer,
  ) async {
    final firestore = await _firestore;
    if (firestore == null) throw const DataUnavailableException();
    // Firestore's own future waits for the server, so offline it never ends.
    unawaited(
      write(firestore.doc(path)).then(
        (_) => onAnswer?.call(isAccepted: true),
        onError: (Object error) {
          // The path holds a uid, so log only the kind of error.
          debugPrint('Write rejected: ${_reason(error)}');
          onAnswer?.call(isAccepted: false);
        },
      ),
    );
  }

  @override
  Stream<List<WatchedDocument>> watch(
    String collection, {
    required String field,
    required String isEqualTo,
    required String highestFirstBy,
    required int limit,
  }) async* {
    final firestore = await _firestore;
    if (firestore == null) throw const DataUnavailableException();
    yield* firestore
        .collection(collection)
        .where(field, isEqualTo: isEqualTo)
        .orderBy(highestFirstBy, descending: true)
        .limit(limit)
        // Without these, "accepted by the server" would not be a change.
        .snapshots(includeMetadataChanges: true)
        .handleError((Object error) {
          debugPrint('Could not watch: ${_reason(error)}');
          throw const DataUnavailableException();
        })
        .map(
          (snapshot) => [
            for (final document in snapshot.docs)
              (
                document: (
                  id: document.id,
                  data: datesFromTimestamps(document.data()),
                ),
                isPending: document.metadata.hasPendingWrites,
              ),
          ],
        );
  }

  Future<T> _read<T>(
    ReadFrom from,
    Future<T> Function(FirebaseFirestore firestore, GetOptions options) read,
  ) async {
    Future<T> run() async {
      final firestore = await _firestore;
      if (firestore == null) throw const DataUnavailableException();
      return read(
        firestore,
        GetOptions(
          source: from == ReadFrom.cache ? Source.cache : Source.server,
        ),
      );
    }

    try {
      return await run().timeout(
        from == ReadFrom.cache ? _cacheLimit : _serverLimit,
      );
    } on DataUnavailableException {
      rethrow;
    } on Exception catch (error) {
      debugPrint('Could not read from the ${from.name}: ${_reason(error)}');
      throw const DataUnavailableException();
    }
  }

  static String _reason(Object error) =>
      error is FirebaseException ? error.code : '${error.runtimeType}';
}

/// Changes every [Timestamp] in [map], at any depth, to a [DateTime]. This
/// keeps Firebase types out of the domain models.
@visibleForTesting
Map<String, dynamic> datesFromTimestamps(Map<String, dynamic> map) =>
    map.map((key, value) => MapEntry(key, _convert(value)));

Object? _convert(Object? value) => switch (value) {
  final Timestamp timestamp => timestamp.toDate(),
  final Map<String, dynamic> map => datesFromTimestamps(map),
  final List<dynamic> list => [for (final item in list) _convert(item)],
  _ => value,
};
