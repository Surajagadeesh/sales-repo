public class NotificationController {

    @AuraEnabled(cacheable=true)
    public static List<Notification_record__c> getNotifications(Date startDate, Date endDate){

        return [
            SELECT Id, Name, status__c, source__c, Group__r.Name, Notification_Date__c
               FROM Notification_record__c
               WHERE  Notification_Date__c >= :startDate
              AND Notification_Date__c <= :endDate
              ORDER BY Notification_Date__c DESC
              
        ];
    }
}