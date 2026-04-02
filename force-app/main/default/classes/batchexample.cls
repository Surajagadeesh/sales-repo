public class batchexample implements Database.Batchable<sObject> {
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT Id, status__c FROM Contact');
    }
    public void execute(Database.BatchableContext bc, List<Contact> contacts){
        for(Contact c : contacts){
            c.status__c = 'Active';
        }
        update contacts;
    }
    public void finish(Database.BatchableContext bc){
        system.debug('Batch completed succeccfully');
    }

}