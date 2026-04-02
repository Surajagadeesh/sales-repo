public class handler2 {
    
    
    Public static void  deleteMethod(List<Invoice__c> oldList){
        Set<Id> accIds = new Set<Id>();
        for(Invoice__c inv :oldList  ){
            if(inv.Account__c != null && inv.amount__c != 0){
                accIds.add(inv.Account__c);
            }
        }
        
    if(accIds.isEmpty()){
        return;
    }
        
  	updateAccounts(accIds);
  }
    

     public static void insertAndUpdateMethod(List<Invoice__c> newList, Map<Id, Invoice__c> oldMap){

    Set<Id> accIds = new Set<Id>();

    for(Invoice__c record : newList){

        Invoice__c oldRecord = (oldMap != null) ? oldMap.get(record.Id) : null;

        
        if (
            (oldRecord == null && record.Account__c != null) // Insert
             ||
            (oldRecord != null && (
                record.Account__c != oldRecord.Account__c     // Account changed
                ||
                record.invoice_amount__c != oldRecord.invoice_amount__c // Amount changed
            ))
        ){
            if(record.Account__c != null){
                accIds.add(record.Account__c);
            }

            if(oldRecord != null && oldRecord.Account__c != null){
                accIds.add(oldRecord.Account__c);
            }
        }
    }

    if(accIds.isEmpty()){
        return;
    }

    updateAccounts(accIds);

}
    
    public static void updateAccounts(Set<Id> accIds){
             Map<Id, Account> accMap = new Map<Id, Account>([
            SELECT Id, Total_Amount__c,
                (SELECT Id, invoice_amount__c FROM Invoices__r)
            FROM Account
            WHERE Id IN :accIds
        ]);
    
        
        for(Account acc : accMap.values()){
            Decimal totalAmount = 0;
    
            for(Invoice__c inv : acc.Invoices__r){
                if(inv.invoice_amount__c != null){
                    totalAmount += inv.invoice_amount__c;
                }
            }
    
            acc.Total_Amount__c = totalAmount;
        }
    
        
        if(!accMap.isEmpty()){
            update accMap.values();
        }
    }


}