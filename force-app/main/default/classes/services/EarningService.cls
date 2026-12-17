public inherited sharing class EarningService {
  private static final String HDFC = 'HDFC';
  private static final String PLUXEE = 'Pluxee';
  public static void createTransactionItems(List<Earning__c> earnings) {
    if (earnings == null || earnings.isEmpty()) {
      return;
    }

    // Retrieve required transactions
    Map<String, Id> transactionIdsByName = new Map<String, Id>();

    for (
      Transaction__c txn : TransactionSelector.selectByNames(
        new Set<String>{ HDFC, PLUXEE }
      )
    ) {
      transactionIdsByName.put(txn.Name, txn.Id);
    }

    // Both transactions are required
    if (
      !transactionIdsByName.containsKey(HDFC) ||
      !transactionIdsByName.containsKey(PLUXEE)
    ) {
      throw new EarningProcessingException(
        'HDFC or Pluxee transaction configuration is missing.'
      );
    }

    List<Transaction_Item__c> transactionItems = new List<Transaction_Item__c>();

    for (Earning__c earning : earnings) {
      if (earning.Credit_Date__c == null) {
        throw new EarningProcessingException(
          'Credit Date is required to create transaction items.'
        );
      }

      String period = earning.Month__c + ' ' + earning.Credit_Date__c.year();

      // Salary transaction
      transactionItems.add(
        new Transaction_Item__c(
          Transaction__c = transactionIdsByName.get(HDFC),
          Date__c = earning.Credit_Date__c,
          Description__c = 'Salary Credited for ' + period,
          Type__c = 'Credit',
          Source_Record_Id__c = earning.Id,
          Amount__c = earning.Net_In_Hand__c
        )
      );

      // Pluxee transaction
      transactionItems.add(
        new Transaction_Item__c(
          Transaction__c = transactionIdsByName.get(PLUXEE),
          Date__c = earning.Credit_Date__c,
          Description__c = 'Food Coupen Alloted for ' + period,
          Type__c = 'Credit',
          Source_Record_Id__c = earning.Id,
          Amount__c = 2000
        )
      );
    }

    insert transactionItems;
  }

  public class EarningProcessingException extends Exception {
  }
}
