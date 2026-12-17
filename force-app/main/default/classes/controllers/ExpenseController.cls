public with sharing class ExpenseController {
  @AuraEnabled(cacheable=true)
  public static Map<String, Decimal> calculateDifference() {
    return ExpenseService.getExpenseDifference();
  }

  @AuraEnabled(cacheable=true)
  public static Id getCurrentExpenseId() {
    Date currentDate = Date.today();
    List<Expense__c> expenseList = ExpenseSelector.selectExpenseByDate(
      currentDate
    );
    if (!expenseList.isEmpty()) {
      return expenseList[0].Id;
    }

    return '';
  }

  @AuraEnabled(cacheable=true)
  public static List<Expense__c> getAllExpensesByView() {
    return ExpenseService.expenseReportByView();
  }

  @AuraEnabled(cacheable=true)
  public static List<Expense_Line_Item__c> getExpenseList(
    Date fromDate,
    Date toDate,
    String expenseBy
  ) {
    return ExpenseLineItemSelector.selectExpensesByEntityAndOptionalDateRange(
      expenseBy,
      fromDate,
      toDate
    );
  }

  @AuraEnabled
  public static List<Expense_Line_Item__c> searchExpense(
    String searchtext,
    Boolean fromAll
  ) {
    return ExpenseService.findExpensesByTerm(searchtext, fromAll);
  }

  @AuraEnabled(cacheable=true)
  public static List<ExpenseWrapper> getExpenses(
    Date startDate,
    Date endDate,
    String expenseBy
  ) {
    return ExpenseService.expenseReport(startDate, endDate, expenseBy);
  }

  @AuraEnabled(cacheable=true)
  public static List<ExpenseWrapper> getCurrentMonthExpenses(String expenseBy) {
    try {
      return ExpenseService.getCurrentMonthExpensesByPerson(expenseBy);
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }

  @AuraEnabled
  public static String deleteELI(List<String> recordIds) {
    List<Expense_Line_Item__c> expenseList = ExpenseLineItemSelector.selectExpenseLineItemsById(
      recordIds
    );
    delete expenseList;
    return 'success';
  }

  @AuraEnabled
  public static void updateCCStatements(String recordId, String paymentDate) {
    try {
      Date payDate = Date.parse(paymentDate);
      ExpenseService.settlePayment(recordId, payDate);
    } catch (Exception exp) {
      throw new AuraHandledException('Save Failed** : ' + exp.getMessage());
    }
  }

  @AuraEnabled
  public static Map<String, List<CreditCardWrapper>> getCCStatements(
    Integer month,
    Integer year
  ) {
    return ExpenseService.getCreditCardWrappersBySource(month, year);
  }
}
