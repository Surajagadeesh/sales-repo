trigger AccountTrigger on Account (after update, after insert) {
    if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            AccountTriggerHandler.updateContactOwners(Trigger.new, Trigger.oldMap);
        }
        AccountTriggerHandler.createOppForAgriAccounts(Trigger.new);
    }
}