public inherited sharing class ExpenseSelector extends BaseSelector {
  private static final Set<String> EXPENSE_FIELDS = new Set<String>{
    'Id',
    'Name',
    'Start_Date__c',
    'End_Date__c',
    'Diff__c',
    'Sriram__c',
    'Other__c',
    'Ragini__c',
    'Shivam__c'
  };

  public static List<Expense__c> selectExpenseByDate(Date expenseDate) {
    if (expenseDate == null) {
      return new List<Expense__c>();
    }

    String condition = 'Start_Date__c <= :expenseDate AND End_Date__c >= :expenseDate';
    List<Expense__c> expenses = executeQuery(
      'Expense__c',
      EXPENSE_FIELDS,
      condition,
      new Map<String, Object>{ 'expenseDate' => expenseDate }
    );

    return expenses.isEmpty() ? null : expenses;
  }

  public static List<Expense__c> selectAllOrderedExpenses(String orderBy) {
    List<Expense__c> expenses = executeQuery(
      'Expense__c',
      EXPENSE_FIELDS,
      null,
      null,
      orderBy
    );

    return expenses.isEmpty() ? null : expenses;
  }

  public static List<Expense__c> selectOrderedExpensesByDateRange(
    Date fromDate,
    Date toDate,
    String orderBy
  ) {
    if (fromDate == null && toDate == null) {
      return new List<Expense__c>();
    }

    String condition = 'Start_Date__c >= :fromDate AND Start_Date__c <= :toDate';
    List<Expense__c> expenses = executeQuery(
      'Expense__c',
      EXPENSE_FIELDS,
      condition,
      new Map<String, Object>{ 'fromDate' => fromDate, 'toDate' => toDate },
      orderBy
    );

    return expenses.isEmpty() ? null : expenses;
  }

  public static List<Expense__c> selectExpensesAfterDate(
    Date startDate,
    String orderBy
  ) {
    if (startDate == null) {
      return new List<Expense__c>();
    }

    return (List<Expense__c>) executeQuery(
      'Expense__c',
      EXPENSE_FIELDS,
      'Start_Date__c > :startDate',
      new Map<String, Object>{ 'startDate' => startDate },
      orderBy
    );
  }
}
