import 'package:drift/drift.dart';

import '../../financial_engine/execution/operation_execution_envelope.dart';
import 'wafferly_database.dart';

/// The fixed rejection reason of a Principal that may not act on a Book. It
/// carries no detail about the Book or its stored operations.
const bookAccessDeniedReason = 'book_access_denied';

/// The rejection reason of a Book that does not exist.
const bookNotFoundReason = 'book_not_found';

enum DriftBookAccess { allowed, denied, bookNotFound }

/// Owner-only Book access (D-4): the initiating Principal must be the Book's
/// `owner_principal_id`. There is no Membership or Member fallback.
///
/// It decides who may act on a Book; it does not authenticate the Principal.
///
/// Built only by `DriftFinancialEngineFactory` and by
/// `DriftAccountOpeningService`.
final class DriftBookAccessPolicy {
  const DriftBookAccessPolicy(this._db);

  final WafferlyDatabase _db;

  /// Reads only. Inside a transaction it reads that transaction's state.
  Future<DriftBookAccess> check(OperationScope scope) async {
    final book = await _db
        .customSelect(
          'SELECT owner_principal_id FROM books WHERE book_id = ?',
          variables: [Variable<String>(scope.bookId)],
        )
        .getSingleOrNull();
    if (book == null) return DriftBookAccess.bookNotFound;
    return book.read<String>('owner_principal_id') ==
            scope.initiatedByPrincipalId
        ? DriftBookAccess.allowed
        : DriftBookAccess.denied;
  }
}
