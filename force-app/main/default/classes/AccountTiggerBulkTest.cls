@isTest
public class AccountTiggerBulkTest{
    @isTest
    static void testBulkInsert(){
        list<account> acclist = new list<account>();
        for(integer i = 0; i < 5; i++){
            acclist.add(new account(name = 'test' + i));
        }
        insert acclist;
        
        list<contact> conlist = [select id from contact where accountid in : acclist];
        
        system.assertequals(5, conlist.size(),
                           '5 contacts should be created');
    }
}