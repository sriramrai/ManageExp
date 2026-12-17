public inherited sharing class CreditCardWrapper {
  @AuraEnabled
  public String bank { get; set; }
  @AuraEnabled
  public String purchasedDate { get; set; }
  @AuraEnabled
  public String dueDate { get; set; }
  @AuraEnabled
  public String details { get; set; }
  @AuraEnabled
  public Decimal amount { get; set; }
  @AuraEnabled
  public Id recordId { get; set; }
  @AuraEnabled
  public Boolean isSettled { get; set; }

  public CreditCardWrapper(
    Id recordId,
    String bank,
    Date purchasedDate,
    Date dueDate,
    Decimal amount,
    String details,
    Boolean isSettled
  ) {
    this.recordId = recordId;
    this.bank = bank;
    this.purchasedDate = DateTime.newInstance(
        purchasedDate.year(),
        purchasedDate.month(),
        purchasedDate.day()
      )
      .format('dd, MMM');
    this.dueDate = DateTime.newInstance(
        dueDate.year(),
        dueDate.month(),
        dueDate.day()
      )
      .format('dd, MMM');
    this.amount = amount.setScale(2);
    this.details = details;
    this.isSettled = isSettled;
  }
}
