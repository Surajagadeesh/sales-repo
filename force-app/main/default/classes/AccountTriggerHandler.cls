public class AccountTriggerHandler {
    public static void updateContactOwners(List<Account> newAccs, Map<Id, Account> oldAccs) {
        Set<Id> accIds = new Set<Id>();
        for (Account acc : newAccs) {
            if (acc.OwnerId != oldAccs.get(acc.Id).OwnerId) {
                accIds.add(acc.Id);
            }
        }
        if (accIds.isEmpty()) return;

        List<Contact> contactsToUpdate = new List<Contact>();
        for (Contact con : [SELECT Id, AccountId FROM Contact WHERE AccountId IN :accIds]) {
            con.OwnerId = newAccs.get(0).OwnerId; // simplified
            contactsToUpdate.add(con);
        }
        if (!contactsToUpdate.isEmpty()) update contactsToUpdate;
    }
        
        
    public static void createOppForAgriAccounts(List<Account> accs) {
        List<Opportunity> opps = new List<Opportunity>();
        for (Account acc : accs) {
            if (acc.Industry == 'Agriculture') {
                opps.add(new Opportunity(
                    Name = acc.Name + ' Opportunity',
                    StageName = 'Prospecting',
                    CloseDate = System.today().addDays(30),
                    AccountId = acc.Id
                ));
            }
        }
        if (!opps.isEmpty()) insert opps;
    }

}