public with sharing class CarController {
    @AuraEnabled(cacheable=true)
    public static List<Car__c> getCars(String searchTerm, Integer limitSize) {
        Integer lim = (limitSize == null) ? 50 : limitSize;
        if (String.isBlank(searchTerm)) {
            return [SELECT Id, Name, Price__c, Brand__c, Year__c, Description__c, Image_URL__c, Stock__c
                    FROM Car__c ORDER BY CreatedDate DESC LIMIT :lim];
        }
        String likeTerm = '%' + searchTerm + '%';
        return [SELECT Id, Name, Price__c, Brand__c, Year__c, Description__c, Image_URL__c, Stock__c
                FROM Car__c WHERE Name LIKE :likeTerm OR Brand__c LIKE :likeTerm ORDER BY CreatedDate DESC LIMIT :lim];
    }

    @AuraEnabled(cacheable=true)
    public static Car__c getCarById(Id carId) {
        return [SELECT Id, Name, Price__c, Brand__c, Year__c, Description__c, Image_URL__c, Stock__c FROM Car__c WHERE Id=:carId LIMIT 1];
    }
}