class ExpenseEntry {
  const ExpenseEntry({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.amountCents,
    required this.currency,
    required this.expenseDate,
    required this.vendor,
    required this.description,
  });

  final String id;
  final String projectId;
  final String projectTitle;
  final int amountCents;
  final String currency;
  final DateTime expenseDate;
  final String vendor;
  final String description;
}
