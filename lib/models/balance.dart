class Balance {
  final double income;
  final double expense;
  final double balance;

  Balance({
    required this.income,
    required this.expense,
  }) : balance = income - expense;

  Balance.zero()
      : income = 0,
        expense = 0,
        balance = 0;
}
