public class contactHandler {
    public static void setPhone(list<contact> contacts){
        for (contact c : contacts){
            if (c.AccountId != null && c.Phone == null){
                c.Phone = [SELECT Phone FROM Account WHERE Id =: c.AccountId].Phone;
            }
        }
    }

}