@isTest
public class handler2Test {

    
    @isTest
    static void testInsertAndAllUpdates() {

      
        Account acc1 = new Account(Name = 'Account 1');
        Account acc2 = new Account(Name = 'Account 2');
        insert new List<Account>{acc1, acc2};

        
        Invoice__c inv = new Invoice__c(
            Name = 'Invoice 1',
            Account__c = acc1.Id,
            invoice_amount__c = 100
        );

        Test.startTest();

        insert inv; 
        inv.invoice_amount__c = 200;
        update inv; 

        
        inv.Account__c = acc2.Id;
        update inv; 
        Test.stopTest();

        
        Account a1 = [SELECT Total_Amount__c FROM Account WHERE Id = :acc1.Id];
        Account a2 = [SELECT Total_Amount__c FROM Account WHERE Id = :acc2.Id];

        System.assertEquals(0, a1.Total_Amount__c);
        System.assertEquals(200, a2.Total_Amount__c);
    }


  
    @isTest
    static void testDeleteOnly() {

       
        Account acc = new Account(Name = 'Delete Test Account');
        insert acc;

        
        Invoice__c inv = new Invoice__c(
            Name = 'Invoice Delete',
            Account__c = acc.Id,
            invoice_amount__c = 150
        );

        insert inv;

        Test.startTest();

        delete inv; 

        Test.stopTest();

       
        Account updatedAcc = [SELECT Total_Amount__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(0, updatedAcc.Total_Amount__c);
    }
}