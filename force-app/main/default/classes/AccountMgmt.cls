@RestResource(urlMapping = '/accountMgmt/')
global class AccountMgmt {
    @httpGet
    
    global static List<Account> getTopAccounts(){
        List<Account> accList = [select id,industry,rating,annualrevenue from account where annualrevenue != null order by  annualrevenue limit 10];
        return accList;
    }

}