public with sharing class BikeOrderInvoice1Controller {
    public BikeOrder__c orderRec { get; set; }
    public List<BikeOrderItem__c> orderItems { get; set; }
    public String customerName { get; set; }
    public String customerEmail { get; set; }

    public BikeOrderInvoice1Controller(ApexPages.StandardController stdCtrl) {
        orderRec = (BikeOrder__c) stdCtrl.getRecord();

        // Fetch related order items
        orderItems = [
            SELECT Id, Bike__r.Name, Quantity_Bike__c, Price_Bike__c
            FROM BikeOrderItem__c
            WHERE BikeOrder__c = :orderRec.Id
        ];

        // Fetch user details (buyer)
        User u = [SELECT Id, Name, Username FROM User WHERE Id = :orderRec.User__c LIMIT 1];
        customerName = u.Name;
        customerEmail = u.Username; // Username works as login/email
    }
}