public with sharing class EarningTriggerHandler {
  List<Earning__c> newList = new List<Earning__c>();
  List<Earning__c> oldList = new List<Earning__c>();
  Map<Id, Earning__c> newMap = new Map<Id, Earning__c>();
  Map<Id, Earning__c> oldMap = new Map<Id, Earning__c>();

  public EarningTriggerHandler() {
  }

  public EarningTriggerHandler(
    List<Earning__c> newList,
    Map<Id, Earning__c> newMap,
    List<Earning__c> oldList,
    Map<Id, Earning__c> oldMap
  ) {
    this.newList = newList;
    this.oldList = oldList;
    this.newMap = newMap;
    this.oldMap = oldMap;
  }

  public void handleBeforeDelete() {
  }

  public void handleAfterInsert() {
    EarningService.createTransactionItems(newList);
  }

  public void handleAfterUpdate() {
  }
}
