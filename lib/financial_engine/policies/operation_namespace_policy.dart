import '../operations/operation_kind.dart';
import '../operations/operation_namespace.dart';

/// Stable prefix of the `OperationRejected.reason` produced when the Engine's
/// policy does not admit an operation kind. The full reason is
/// `operation_namespace_not_allowed:<OperationKind.wireName>`.
const String operationNamespaceNotAllowedReason =
    'operation_namespace_not_allowed';

/// Path-scoped D-13 allow-list, fixed per Engine instance at construction.
///
/// The Hive path uses [OperationNamespacePolicy.unrestricted]. The Drift path
/// uses [OperationNamespacePolicy.d13FirstSlice], which admits only the
/// operation kinds of the D-13 First Slice, each mapped to its fixed
/// [OperationNamespace]. Every other kind, including correction and deletion
/// whatever the original transaction's namespace, is rejected.
final class OperationNamespacePolicy {
  /// Hive path: every operation kind is admitted (current behavior).
  const OperationNamespacePolicy.unrestricted() : _restricted = false;

  /// Drift path: D-13 First Slice only.
  const OperationNamespacePolicy.d13FirstSlice() : _restricted = true;

  /// The only kinds admitted on the Drift path, each with its fixed namespace.
  static const Map<OperationKind, OperationNamespace> d13FirstSliceNamespaces =
      {
        OperationKind.expense: OperationNamespace.expense,
        OperationKind.openingBalance: OperationNamespace.openingBalance,
      };

  final bool _restricted;

  bool get isRestricted => _restricted;

  bool admits(OperationKind kind) =>
      !_restricted || d13FirstSliceNamespaces.containsKey(kind);

  /// The fixed persisted namespace for an admitted D-13 kind, or null.
  OperationNamespace? namespaceFor(OperationKind kind) =>
      d13FirstSliceNamespaces[kind];

  /// Wire-level D-13 check for persisted or external strings.
  /// Exact and case-sensitive; no trimming.
  static bool d13AdmitsWireName(String value) => d13FirstSliceNamespaces.values
      .any((namespace) => namespace.wireName == value);
}
