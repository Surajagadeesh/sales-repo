public with sharing class OrderController {
    @AuraEnabled
    public static Id createOrder(Id customerId, Id carId, Integer qty) {
        if (qty == null || qty < 1) throw new AuraHandledException('Qty must be >= 1');
        // Lock row to prevent oversell
        Car__c car = [SELECT Id, Price__c, Stock__c FROM Car__c WHERE Id = :carId LIMIT 1 FOR UPDATE];
        if (car.Stock__c != null && car.Stock__c < qty) {
            throw new AuraHandledException('Insufficient stock');
        }
        Decimal total = (car.Price__c == null) ? 0 : car.Price__c * qty;
        Order__c ord = new Order__c(Name='ORD-'+Datetime.now().getTime(), Customer__c=customerId, Car__c=carId,
                                    Quantity__c=qty, Total_Price__c=total, Status__c='Pending');
        insert ord;
        if (car.Stock__c != null) {
            car.Stock__c -= qty;
            update car;
        }
        // Optionally publish Platform Event here
        return ord.Id;
    }
}