/// The D-13 durable success result of one financial operation (D-13 §3).
///
/// It is rebuilt from immutable stored records, so the first response and
/// every replay are equal. It describes the operation's own effect and never
/// an Account's current balance.
final class FinancialOperationReplayResult {
  final String bookId;
  final String operationNamespace;
  final String operationId;

  /// The Transactions this operation created, in ordinal order.
  final List<CreatedTransactionResult> createdTransactions;

  /// The operation's effect on user Accounts, ordered by Account id, then
  /// currency code.
  final List<AccountBalanceDelta> balanceDeltas;

  FinancialOperationReplayResult({
    required this.bookId,
    required this.operationNamespace,
    required this.operationId,
    required List<CreatedTransactionResult> createdTransactions,
    required List<AccountBalanceDelta> balanceDeltas,
  }) : createdTransactions = List.unmodifiable(createdTransactions),
       balanceDeltas = List.unmodifiable(balanceDeltas);

  @override
  bool operator ==(Object other) =>
      other is FinancialOperationReplayResult &&
      other.bookId == bookId &&
      other.operationNamespace == operationNamespace &&
      other.operationId == operationId &&
      _sameItems(other.createdTransactions, createdTransactions) &&
      _sameItems(other.balanceDeltas, balanceDeltas);

  @override
  int get hashCode => Object.hash(
    bookId,
    operationNamespace,
    operationId,
    Object.hashAll(createdTransactions),
    Object.hashAll(balanceDeltas),
  );

  static bool _sameItems(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// One Transaction created by the operation and its posted primary Journal.
final class CreatedTransactionResult {
  /// Contiguous, 1-based.
  final int ordinal;
  final String transactionId;
  final String primaryJournalId;

  const CreatedTransactionResult({
    required this.ordinal,
    required this.transactionId,
    required this.primaryJournalId,
  });

  @override
  bool operator ==(Object other) =>
      other is CreatedTransactionResult &&
      other.ordinal == ordinal &&
      other.transactionId == transactionId &&
      other.primaryJournalId == primaryJournalId;

  @override
  int get hashCode => Object.hash(ordinal, transactionId, primaryJournalId);
}

/// The operation's effect on one user Account in one currency.
final class AccountBalanceDelta {
  final String accountId;
  final String currencyCode;

  /// Exact minor units, signed in the Account's normal-balance convention.
  final int amountMinor;

  const AccountBalanceDelta({
    required this.accountId,
    required this.currencyCode,
    required this.amountMinor,
  });

  @override
  bool operator ==(Object other) =>
      other is AccountBalanceDelta &&
      other.accountId == accountId &&
      other.currencyCode == currencyCode &&
      other.amountMinor == amountMinor;

  @override
  int get hashCode => Object.hash(accountId, currencyCode, amountMinor);
}
