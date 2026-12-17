public inherited sharing class ExpenseWrapper {
  @AuraEnabled
  public String expenseDate;
  @AuraEnabled
  public Integer amount;
  @AuraEnabled
  public String description;
  @AuraEnabled
  public Id id;
  @AuraEnabled
  public String recordURL;
  @AuraEnabled
  public String expenseName;
  @AuraEnabled
  public String leadBy;
  @AuraEnabled
  public Integer difference;
  @AuraEnabled
  public String debitedBy;
  @AuraEnabled
  public Integer ragini;
  @AuraEnabled
  public Integer sriram;

  private String formatDate(Date dt) {
    String dateFormat = 'd MMM, yyyy';
    Datetime dtime = Datetime.newInstance(dt.year(), dt.month(), dt.day());
    return dtime.format(dateFormat);
  }

  public ExpenseWrapper() {
  }

  public ExpenseWrapper(Expense__c exp) {
    this.expenseName = exp.Name;
    this.ragini = Integer.valueOf(exp.Ragini__c);
    this.sriram = Integer.valueOf(exp.Other__c);
    this.Id = exp.Id;
  }

  public ExpenseWrapper(String name, Decimal amount, Id id) {
    this.id = id;
    this.expenseName = name;
    this.amount = Integer.valueOf(amount);
  }

  public ExpenseWrapper(
    Id id,
    Date ed,
    Decimal amt,
    String description,
    String debitedBy
  ) {
    this.id = id;
    this.expenseDate = formatDate(ed);
    this.amount = Integer.valueOf(amt);
    this.description = description;
    this.recordURL = '/' + id;
    this.debitedBy = debitedBy;
  }

  public ExpenseWrapper(Id id, String name, Decimal difference) {
    this.id = id;
    this.expenseName = name;
    this.recordURL = '/' + id;
    this.leadBy = (difference > 0) ? 'Sriram' : 'Shivam';

    this.difference = Math.abs(Integer.valueOf(difference));
  }
}
