public with sharing class ExpenseLineItemSelector extends BaseSelector {
  private static final Set<String> ELI_FIELDS = new Set<String>{
    'Id',
    'Date__c',
    'Amount__c',
    'Details__c',
    'Debited_By__c',
    'Category__c'
  };

  public static List<Expense_Line_Item__c> selectExpenseLineItemsById(
    List<Id> recordIds
  ) {
    if (recordIds == null || recordIds.isEmpty()) {
      return null;
    }
    String condition = 'Id IN :recordIds';

    List<Expense_Line_Item__c> expenseLineItems = (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      condition,
      new Map<String, Object>{ 'recordIds' => recordIds }
    );

    return expenseLineItems.isEmpty() ? null : expenseLineItems;
  }

  public static List<Expense_Line_Item__c> selectOrderedExpensesByEntityAndExpenseName(
    String entity,
    String expenseName,
    String orderBy
  ) {
    if (entity == null && expenseName == null) {
      return new List<Expense_Line_Item__c>();
    }

    String condition = 'Debited_By__c = :entity AND Expense__r.Name = :expenseName';
    List<Expense_Line_Item__c> expenseLineItems = (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      condition,
      new Map<String, Object>{
        'entity' => entity,
        'expenseName' => expenseName
      },
      orderBy
    );

    return expenseLineItems.isEmpty() ? null : expenseLineItems;
  }

  public static List<Expense_Line_Item__c> selectOrderedExpensesByEntityAndRange(
    Date fromDate,
    Date toDate,
    List<String> entity,
    String orderBy
  ) {
    if (entity == null && fromDate == null && toDate == null) {
      return new List<Expense_Line_Item__c>();
    }

    String condition = 'Debited_By__c IN :entity AND Date__c >= :fromDate AND Date__c <= :toDate';
    List<Expense_Line_Item__c> expenseLineItems = (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      condition,
      new Map<String, Object>{
        'entity' => entity,
        'fromDate' => fromDate,
        'toDate' => toDate
      },
      orderBy
    );

    return expenseLineItems;
  }

  public static List<Expense_Line_Item__c> selectOrderedExpensesByRange(
    Date fromDate,
    Date toDate,
    String orderBy
  ) {
    if (fromDate == null && toDate == null) {
      return new List<Expense_Line_Item__c>();
    }

    String condition = 'Date__c >= :fromDate AND Date__c <= :toDate';
    List<Expense_Line_Item__c> expenseLineItems = (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      condition,
      new Map<String, Object>{ 'fromDate' => fromDate, 'toDate' => toDate },
      orderBy
    );

    return expenseLineItems;
  }

  public static List<Expense_Line_Item__c> selectOrderedTermBasedExpenses(
    Date fromDate,
    Date toDate,
    String searchTerm,
    Boolean findAll
  ) {
    if (fromDate == null && toDate == null && searchTerm == null) {
      return new List<Expense_Line_Item__c>();
    }

    String condition = ' (Details__c LIKE :searchTerm)';
    if (!findAll) {
      condition += ' AND Date__c >= :fromDate AND Date__c <= :toDate';
    }
    List<Expense_Line_Item__c> expenseLineItems = (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      condition,
      new Map<String, Object>{
        'fromDate' => fromDate,
        'toDate' => toDate,
        'searchTerm' => searchTerm
      },
      'Date__c DESC'
    );

    return expenseLineItems;
  }

  public static List<Expense_Line_Item__c> selectExpensesByEntityAndOptionalDateRange(
    String expenseBy,
    Date fromDate,
    Date toDate
  ) {
    if (String.isBlank(expenseBy)) {
      return new List<Expense_Line_Item__c>();
    }

    List<String> conditions = new List<String>{
      'Debited_By__c IN :expenseByList'
    };

    Map<String, Object> bindValues = new Map<String, Object>{
      'expenseByList' => new List<String>{ expenseBy }
    };

    if (fromDate != null && toDate != null) {
      conditions.add('Date__c >= :fromDate');
      conditions.add('Date__c <= :toDate');

      bindValues.put('fromDate', fromDate);
      bindValues.put('toDate', toDate);
    }

    return (List<Expense_Line_Item__c>) executeQuery(
      'Expense_Line_Item__c',
      ELI_FIELDS,
      String.join(conditions, ' AND '),
      bindValues,
      'Date__c DESC'
    );
  }
}
