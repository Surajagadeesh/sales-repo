public class invoiceTriggerHandler {
    
    public static void updateStudentAndTrainer(List<Invoice__c> invoices) {
        Set<Id> studentIds = new Set<Id>();
        Set<Id> trainerIds = new Set<Id>();

        // Collect related Students and Trainers
        for (Invoice__c inv : invoices) {
            if (inv.Student__c != null) {
                studentIds.add(inv.Student__c);
            }
            if (inv.Trainer__c != null) {
                trainerIds.add(inv.Trainer__c);
            }
        }

        // === Aggregate Student Fees ===
        Map<Id, Decimal> studentFeeMap = new Map<Id, Decimal>();
        if (!studentIds.isEmpty()) {
            for (AggregateResult ar : [
                SELECT Student__c st, SUM(Fee__c) totalFee
                FROM Invoice__c
                WHERE Student__c IN :studentIds
                GROUP BY Student__c
            ]) {
                studentFeeMap.put((Id)ar.get('st'), (Decimal)ar.get('totalFee'));
            }
        }

        // === Aggregate Trainer Fees ===
        Map<Id, Decimal> trainerFeeMap = new Map<Id, Decimal>();
        if (!trainerIds.isEmpty()) {
            for (AggregateResult ar : [
                SELECT Trainer__c tr, SUM(Fee__c) totalFee
                FROM Invoice__c
                WHERE Trainer__c IN :trainerIds
                GROUP BY Trainer__c
            ]) {
                trainerFeeMap.put((Id)ar.get('tr'), (Decimal)ar.get('totalFee'));
            }
        }

        // === Prepare Student Updates ===
        List<Student__c> studentsToUpdate = new List<Student__c>();
        for (Id sid : studentIds) {
            Decimal totalFee = studentFeeMap.containsKey(sid) ? studentFeeMap.get(sid) : 0;
            studentsToUpdate.add(new Student__c(Id = sid, Total_Fee__c = totalFee));
        }

        // === Prepare Trainer Updates ===
        List<Trainer__c> trainersToUpdate = new List<Trainer__c>();
        for (Id tid : trainerIds) {
            Decimal totalFee = trainerFeeMap.containsKey(tid) ? trainerFeeMap.get(tid) : 0;
            trainersToUpdate.add(new Trainer__c(Id = tid, Total_Fee__c = totalFee));
        }

        // === Save Updates ===
        if (!studentsToUpdate.isEmpty()) {
            update studentsToUpdate;
        }
        if (!trainersToUpdate.isEmpty()) {
            update trainersToUpdate;
        }
    }
}