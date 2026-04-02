trigger InvoiceTrigger on Invoice__c (after insert, after update, after delete, after undelete) {

if(Trigger.isAfter ){
      if(Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete){
               Handler2.insertAndUpdateMethod(Trigger.new, Trigger.oldMap);
     }
     if(Trigger.isDelete){
        Handler2.deleteMethod(Trigger.old);
    }

 }
    
 

}