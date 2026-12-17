public inherited sharing class ExpenseService {
  public static Map<String, List<CreditCardWrapper>> getCreditCardWrappersBySource(
    Integer month,
    Integer year
  ) {
    Date sDate = Date.newInstance(year, month, 1);
    Integer noOfDays = Date.daysInMonth(year, month);
    Date eDate = Date.newInstance(year, month, noOfDays);
    List<Payment__c> payments = PaymentSelector.selectUnsettledPayments(
      sDate,
      eDate
    );
    Map<String, List<CreditCardWrapper>> wrapperMap = new Map<String, List<CreditCardWrapper>>();
    for (Payment__c payment : payments) {
      Date purchasedDate = payment.Purchased_Date__c;
      Date dueDate = payment.Due_Date__c;
      String mapKey = payment.Source__c;
      if (
        (dueDate >= sDate && dueDate <= eDate) ||
        (dueDate <= eDate && !payment.Settled__c)
      ) {
        mapKey += '-DUETM'; //Due this month
      } else {
        mapKey += '-DUENM'; //Due Next month
      }
      Boolean isSettled = payment.Payment_Date__c == null ? false : true;
      CreditCardWrapper cw = new CreditCardWrapper(
        payment.Id,
        payment.Source__c,
        purchasedDate,
        payment.Due_Date__c,
        payment.Amount__c,
        payment.Description__c,
        isSettled
      );
      if (!wrapperMap.containsKey(mapKey)) {
        wrapperMap.put(mapKey, new List<CreditCardWrapper>{ cw });
      } else {
        wrapperMap.get(mapKey).add(cw);
      }
    }
    return wrapperMap;
  }

  public static void settlePayment(Id paymentId, Date paymentDate) {
    System.debug('recordId***** : ' + paymentId);
    System.debug('paymentDate**** : ' + paymentDate);
    Payment__c pay = new Payment__c(Id = paymentId);
    pay.Payment_Date__c = paymentDate;
    pay.Settled__c = true;
    update pay;

    Payment__c payment = PaymentSelector.selectPaymentsById(
      new List<Id>{ paymentId }
    )[0];
    String bankName = payment.Source__c == 'Axis CC' ? 'Axis' : 'SC';
    Transaction__c tnx = TransactionSelector.selectTransactionsByName(bankName);
    createTransactionItem(payment, tnx);
  }

  private static void createTransactionItem(
    Payment__c payment,
    Transaction__c tnx
  ) {
    if (payment == null || tnx == null) {
      throw new AuraHandledException('Payment or Transaction is null');
    }
    Transaction_Item__c tnxItem = new Transaction_Item__c();
    tnxItem.Transaction__c = tnx.Id;
    tnxItem.Date__c = payment.Payment_Date__c;
    tnxItem.Amount__c = payment.Amount__c;
    tnxItem.Description__c = 'Credit Card Payment - ' + payment.Description__c;
    tnxItem.Type__c = 'Debit';
    tnxItem.Source_Record_Id__c = payment.Id;
    insert tnxItem;
  }

  public static List<ExpenseWrapper> expenseReport(
    Date startDate,
    Date endDate,
    String expenseBy
  ) {
    List<String> expenseByList = new List<String>();
    if (expenseBy.equals('pastExpenses')) {
      return pastExpenses(3);
    }
    if (expenseBy.equals('Daywise')) {
      expenseByList.add('Sriram');
      expenseByList.add('Ragini');
      expenseByList.add('Other');
    } else {
      expenseByList.add(expenseBy);
    }
    List<ExpenseWrapper> expenses = new List<ExpenseWrapper>();
    for (
      Expense_Line_Item__c lineItem : ExpenseLineItemSelector.selectOrderedExpensesByEntityAndRange(
        startDate,
        endDate,
        expenseByList,
        'Date__c DESC'
      )
    ) {
      ExpenseWrapper ew = new ExpenseWrapper(
        lineItem.Id,
        lineItem.Date__c,
        lineItem.Amount__c,
        lineItem.Details__c,
        lineItem.Debited_By__c
      );
      expenses.add(ew);
    }
    return expenses;
  }

  public static List<ExpenseWrapper> getCurrentMonthExpensesByPerson(
    String expenseBy
  ) {
    String expenseName = deriveExpenseName(Date.today());
    List<ExpenseWrapper> lineItems = new List<ExpenseWrapper>();
    if (expenseBy.equalsIgnoreCase('Leading')) {
      for (
        Expense__c exp : ExpenseSelector.selectAllOrderedExpenses(
          'Start_Date__c DESC'
        )
      ) {
        if (exp.Diff__c != null && exp.Diff__c != 0) {
          ExpenseWrapper ew = new ExpenseWrapper(exp.Id, exp.Name, exp.Diff__c);
          lineItems.add(ew);
        }
      }
    } else {
      for (
        Expense_Line_Item__c expLine : ExpenseLineItemSelector.selectOrderedExpensesByEntityAndExpenseName(
          expenseBy,
          expenseName,
          'Date__c DESC'
        )
      ) {
        ExpenseWrapper ew = new ExpenseWrapper(
          expLine.Id,
          expLine.Date__c,
          expLine.Amount__c,
          expLine.Details__c,
          expLine.Debited_By__c
        );
        lineItems.add(ew);
      }
    }
    return lineItems;
  }

  private static String deriveExpenseName(Date dateValue) {
    Integer month = dateValue.month();
    Integer year = dateValue.year();
    String yearName = String.valueOf(Math.Mod(year, 2000));
    String monthName;
    switch on month {
      when 1 {
        monthName = 'JAN';
      }
      when 2 {
        monthName = 'FEB';
      }
      when 3 {
        monthName = 'MAR';
      }
      when 4 {
        monthName = 'APR';
      }
      when 5 {
        monthName = 'MAY';
      }
      when 6 {
        monthName = 'JUN';
      }
      when 7 {
        monthName = 'JUL';
      }
      when 8 {
        monthName = 'AUG';
      }
      when 9 {
        monthName = 'SEP';
      }
      when 10 {
        monthName = 'OCT';
      }
      when 11 {
        monthName = 'NOV';
      }
      when 12 {
        monthName = 'DEC';
      }
    }

    return monthName + ' ' + yearName;
  }

  public static List<ExpenseWrapper> pastExpenses(Integer last_N_Months) {
    Date currentDate = Date.today();
    Date toDate = currentDate.addMonths(1).toStartOfMonth().addDays(-1);
    Date fromDate = currentDate.toStartOfMonth().addMonths(-last_N_Months);
    List<ExpenseWrapper> expenses = new List<ExpenseWrapper>();
    for (
      Expense__c exp : ExpenseSelector.selectOrderedExpensesByDateRange(
        fromDate,
        toDate,
        'Start_Date__c DESC'
      )
    ) {
      Decimal total = exp.Sriram__c + exp.Other__c;
      expenses.add(new ExpenseWrapper(exp.Name, total, exp.Id));
    }
    return expenses;
  }

  public static List<Expense_Line_Item__c> findExpensesByTerm(
    String searchText,
    Boolean findAll
  ) {
    List<Date> fyDates = ExpenseManagerUtilHelper.getFiscalYear(Date.today());
    Date startDate = fyDates[0];
    Date endDate = fyDates[1];
    String searchTerm = '%' + searchText + '%';
    return ExpenseLineItemSelector.selectOrderedTermBasedExpenses(
      startDate,
      endDate,
      searchTerm,
      findAll
    );
  }

  public static List<Expense__c> expenseReportByView() {
    Date sdate = Date.newInstance(2023, 9, 1);
    return ExpenseSelector.selectExpensesAfterDate(sDate, 'Start_Date__c DESC');
  }

  public static Map<String, Decimal> getExpenseDifference() {
    Map<String, Decimal> resultMap = new Map<String, Decimal>();
    Map<String, Decimal> diffMap = new Map<String, Decimal>{
      'Shivam' => 0,
      'Sriram' => 0
    };
    Date startDate = Date.newInstance(2023, 6, 1);
    Date currentDate = Date.today();
    String expenseName = '';

    for (
      Expense__c exp : ExpenseSelector.selectExpensesAfterDate(startDate, null)
    ) {
      Decimal firstPerson = exp.Shivam__c == null ? 0 : exp.Shivam__c;
      Decimal secondPerson = exp.Sriram__c == null ? 0 : exp.Sriram__c;
      diffMap.put('Shivam', diffMap.get('Shivam') + firstPerson);
      diffMap.put('Sriram', diffMap.get('Sriram') + secondPerson);
      if (exp.Name.equalsIgnoreCase(expenseName)) {
        if (exp.Diff__c > 0) {
          resultMap.put('Current:Sriram', exp.Diff__c);
        } else if (exp.Diff__c < 0) {
          resultMap.put('Current:Shivam', exp.Diff__c);
        }
      }
    }
    if (diffMap.get('Shivam') > diffMap.get('Sriram')) {
      resultMap.put('Shivam', diffMap.get('Shivam') - diffMap.get('Sriram'));
    } else if (diffMap.get('Sriram') > diffMap.get('Shivam')) {
      resultMap.put('Sriram', diffMap.get('Sriram') - diffMap.get('Shivam'));
    } else {
      resultMap.put('Diffrence', 0);
    }
    return resultMap;
  }
}
