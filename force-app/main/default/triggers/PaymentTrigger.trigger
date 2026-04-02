trigger PaymentTrigger on payment__c (
    after insert, after update, after delete, after undelete
) {
    if (Trigger.isAfter) {

        if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete) {
            PaymentHandler.handleAfterInsertUpdateUndelete(
                Trigger.New,
                Trigger.oldMap
            );
        }

        if (Trigger.isDelete) {
            PaymentHandler.handleAfterDelete(Trigger.Old);
        }
    }
}