public class Handler {

    public static void updateAccountInsert(list<invoice__c> invoicelist){
        set<Id> accIds = new set<Id>();
        for(invoice__c  inv : invoicelist){
            if(inv.Account__c != null){
                accIds.add(inv.Account__c);
            }
        }
        map<Id, Account> accWithInvoice = new map<Id, Account>([SELECT Id, Total_Amount__c, (SELECT Id, invoice_amount__c FROM invoices__r) FROM Account WHERE Id IN :accIds ]);
        for(Account  acc :accWithInvoice.values() ){
            Decimal TotalAmount = 0;
            for(invoice__c inv1 : acc.invoices__r){
                TotalAmount=TotalAmount+ inv1.invoice_amount__c;
            }
            acc.Total_Amount__c=TotalAmount;
        }
        update accWithInvoice.values();
        
    }
    
    public static void accountsToUpdate(Map<Id,invoice__c> oldRecords,Map<Id, invoice__c> newRecords){
        Set<Id> accIds = new Set<Id>();
        
        for(invoice__c inv :oldRecords.values()){
            
            Decimal oldAmount = inv.amount__c;
            Id id = inv.Id;
            Decimal newAmount = newRecords.get(id).amount__c;
            
            if(oldAmount != newAmount){
                accIds.add(inv.Account__c);
            }
            
        }
        map<Id, Account> accWithInvoice = new map<Id, Account>([SELECT Id, Total_Amount__c, (SELECT Id, invoice_amount__c FROM invoices__r) FROM Account WHERE Id IN :accIds ]);
        for(Account  acc :accWithInvoice.values() ){
            Decimal TotalAmount = 0;
            for(invoice__c inv1 : acc.invoices__r){
                TotalAmount=TotalAmount+ inv1.invoice_amount__c;
            }
            acc.Total_Amount__c=TotalAmount;
        }
        update accWithInvoice.values();
        
    }
        
    
}