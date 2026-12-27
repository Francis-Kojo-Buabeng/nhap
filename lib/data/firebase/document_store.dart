import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:nhap/domain/repositories/data_unavailable_exception.dart';

/// Where to read from. There is no "either" option on purpose: a normal
/// Firestore read tries the server first, which is slow with a weak signal.
enum ReadFrom { cache, server }

/// One Firestore document, with every `Timestamp` changed to a [DateTime].
typedef StoredDocument = ({String id, Map<String, dynamic> data});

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
  /// device and sends it when there is internet.
  Future<void> set(
    String path,
    Map<String, dynamic> data, {
    required String serverTimeField,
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
  }) async {
    final firestore = await _firestore;
    if (firestore == null) throw const DataUnavailableException();
    // Firestore's own future waits for the server, so offline it never ends.
    unawaited(
      firestore
          .doc(path)
          .set({...data, serverTimeField: FieldValue.serverTimestamp()})
          .catchError(
            // The path holds a uid, so log only the kind of error.
            (Object error) => debugPrint('Write rejected: ${_reason(error)}'),
          ),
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
