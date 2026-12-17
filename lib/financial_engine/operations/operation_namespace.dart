/// Persisted value of `operation_namespace` on the Drift path.
///
/// Holds only the values of the approved `operation_namespaces` catalog
/// (D-13 First Slice). `correction` and `deletion` are operation kinds, never
/// namespace values. A new value is added only together with an approved
/// catalog migration; the catalog parity test fails on either side alone.
enum OperationNamespace {
  expense('expense'),
  openingBalance('opening_balance');

  const OperationNamespace(this.wireName);

  final String wireName;
}
