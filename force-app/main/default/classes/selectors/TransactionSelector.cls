public inherited sharing class TransactionSelector extends BaseSelector {
  private static final Set<String> TRANSACTION_FIELDS = new Set<String>{
    'Id',
    'Name'
  };

  public static Transaction__c selectTransactionsByName(String name) {
    if (String.isBlank(name)) {
      return null;
    }
    String condition = 'Name = :name';

    List<Transaction__c> transactions = (List<Transaction__c>) executeQuery(
      'Transaction__c',
      TRANSACTION_FIELDS,
      condition,
      new Map<String, Object>{ 'name' => name }
    );

    return transactions.isEmpty() ? null : transactions[0];
  }

  public static List<Transaction__c> selectByNames(Set<String> names) {
    if (names == null || names.isEmpty()) {
      return new List<Transaction__c>();
    }

    return (List<Transaction__c>) executeQuery(
      'Transaction__c',
      TRANSACTION_FIELDS,
      'Name IN :names',
      new Map<String, Object>{ 'names' => names }
    );
  }
}
