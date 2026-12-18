import 'dart:convert';

import '../operations/operation_namespace.dart';

/// D-2 idempotency identity `(book_id, operation_namespace, operation_id)`.
///
/// [encode] maps the tuple to the single string key used by
/// `IdempotencyGuard` and `IdempotencyStore`. The encoding is a tagged JSON
/// array, so it is lossless and deterministic for any component value
/// (no ambiguous delimiter); [decode] is its exact inverse.
final class OperationIdentityKey {
  static const String _tag = 'd2';

  final String bookId;
  final OperationNamespace namespace;
  final String operationId;

  OperationIdentityKey({
    required this.bookId,
    required this.namespace,
    required this.operationId,
  }) {
    if (bookId.trim().isEmpty) {
      throw ArgumentError.value(bookId, 'bookId', 'must not be empty');
    }
    if (operationId.trim().isEmpty) {
      throw ArgumentError.value(operationId, 'operationId', 'must not be empty');
    }
  }

  String encode() =>
      jsonEncode(<String>[_tag, bookId, namespace.wireName, operationId]);

  /// Throws [FormatException] for anything that [encode] cannot produce.
  static OperationIdentityKey decode(String key) {
    final Object? decoded;
    try {
      decoded = jsonDecode(key);
    } on FormatException {
      throw FormatException('Not a D-2 operation identity key.', key);
    }
    if (decoded is! List ||
        decoded.length != 4 ||
        decoded.any((part) => part is! String) ||
        decoded[0] != _tag) {
      throw FormatException('Not a D-2 operation identity key.', key);
    }
    final parts = decoded.cast<String>();
    final namespace = OperationNamespace.values
        .where((value) => value.wireName == parts[2])
        .firstOrNull;
    if (namespace == null) {
      throw FormatException('Unknown operation namespace.', key);
    }
    try {
      return OperationIdentityKey(
        bookId: parts[1],
        namespace: namespace,
        operationId: parts[3],
      );
    } on ArgumentError {
      throw FormatException('Not a D-2 operation identity key.', key);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is OperationIdentityKey &&
      other.bookId == bookId &&
      other.namespace == namespace &&
      other.operationId == operationId;

  @override
  int get hashCode => Object.hash(bookId, namespace, operationId);
}

/// Scoped request identity compared by `IdempotencyGuard` on the Drift path.
///
/// The Guard compares one string per key, both for an in-flight reservation
/// and for a stored record. On the Drift path that string is this encoding of
/// (initiating Principal, request fingerprint), so a request with the same
/// D-2 key but another Principal is a conflict in both cases: it never shares
/// an in-flight Future and never replays another Principal's result. The
/// database still stores only the real fingerprint and the Principal in their
/// own Receipt columns. The Hive path does not use this type.
final class ScopedRequestIdentity {
  static const String _tag = 'd2req';

  final String principalId;
  final String requestFingerprint;

  ScopedRequestIdentity({
    required this.principalId,
    required this.requestFingerprint,
  }) {
    if (principalId.trim().isEmpty) {
      throw ArgumentError.value(principalId, 'principalId', 'must not be empty');
    }
    if (requestFingerprint.trim().isEmpty) {
      throw ArgumentError.value(
        requestFingerprint,
        'requestFingerprint',
        'must not be empty',
      );
    }
  }

  String encode() =>
      jsonEncode(<String>[_tag, principalId, requestFingerprint]);

  /// Throws [FormatException] for anything that [encode] cannot produce.
  static ScopedRequestIdentity decode(String value) {
    final Object? decoded;
    try {
      decoded = jsonDecode(value);
    } on FormatException {
      throw FormatException('Not a scoped request identity.', value);
    }
    if (decoded is! List ||
        decoded.length != 3 ||
        decoded.any((part) => part is! String) ||
        decoded[0] != _tag) {
      throw FormatException('Not a scoped request identity.', value);
    }
    final parts = decoded.cast<String>();
    try {
      return ScopedRequestIdentity(
        principalId: parts[1],
        requestFingerprint: parts[2],
      );
    } on ArgumentError {
      throw FormatException('Not a scoped request identity.', value);
    }
  }
}
