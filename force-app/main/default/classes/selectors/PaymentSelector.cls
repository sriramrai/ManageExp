public inherited sharing class PaymentSelector extends BaseSelector {
  private static final Set<String> PAYMENT_FIELDS = new Set<String>{
    'Id',
    'Due_Date__c',
    'Purchased_Date__c',
    'Amount__c',
    'Description__c',
    'Payment_Date__c',
    'Source__c',
    'Settled__c'
  };

  public static List<Payment__c> selectUnsettledPayments(
    Date startDate,
    Date endDate
  ) {
    if (startDate == null || endDate == null) {
      return new List<Payment__c>();
    }
    Date nextMonthEDate = endDate.addMonths(1);
    String condition = '(Due_Date__c >= :startDate AND Due_Date__c <= :nextMonthEDate) OR (Due_Date__c <= :endDate AND Settled__c = FALSE)';
    return (List<Payment__c>) executeQuery(
      'Payment__c',
      PAYMENT_FIELDS,
      condition,
      new Map<String, Object>{
        'startDate' => startDate,
        'endDate' => endDate,
        'nextMonthEDate' => nextMonthEDate
      }
    );
  }

  public static List<Payment__c> selectPaymentsById(List<Id> paymentIds) {
    if (paymentIds == null || paymentIds.isEmpty()) {
      return null;
    }
    String condition = 'Id IN :paymentIds';
    List<Payment__c> payments = executeQuery(
      'Payment__c',
      PAYMENT_FIELDS,
      condition,
      new Map<String, Object>{ 'paymentIds' => paymentIds }
    );
    return payments.isEmpty() ? null : payments;
  }
}
