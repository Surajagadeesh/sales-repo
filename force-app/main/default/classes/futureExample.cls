public class futureExample {
    @future
    public static void updateAccounts(List<Id> accIds){
        List<Account> accs = [SELECT Id, Rating FROM Account WHERE Id IN :accIds];
        for(Account a : accs){
            a.Rating = 'Hot';
        }
        update accs;
    }

}