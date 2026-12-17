/// Typed identity of a submitted [FinancialOperation] class.
///
/// This is the kind of request, not the persisted `operation_namespace`
/// (see `OperationNamespace`). Each [wireName] equals, exactly, the stable
/// discriminator string used by `FinancialOperationFingerprint`, so one
/// vocabulary names each operation. Do not derive a kind from runtimeType.
enum OperationKind {
  balanceReconciliation('balance_reconciliation'),
  commitmentPayment('commitment_payment'),
  correction('correction'),
  createGoalAllocation('create_goal_allocation'),
  creditCardCharge('credit_card_charge'),
  creditCardPayment('credit_card_payment'),
  deletion('deletion'),
  expense('expense'),
  goalSavingTransfer('goal_saving_transfer'),
  goalTransfer('goal_transfer'),
  income('income'),
  openingBalance('opening_balance'),
  transfer('transfer');

  const OperationKind(this.wireName);

  final String wireName;
}
