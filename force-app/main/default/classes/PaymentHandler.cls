public class PaymentHandler {

    // INSERT + UPDATE + UNDELETE
    public static void handleAfterInsertUpdateUndelete(
        List<payment__c> newList,
        Map<Id, payment__c> oldMap
    ) {
        Set<Id> invoiceIds = new Set<Id>();

        for (payment__c rec : newList) {

            // Always consider new invoice
            if (rec.invoice__c != null) {
                invoiceIds.add(rec.invoice__c);
            }

            // Also consider old invoice (for update case)
            if (oldMap != null) {
                payment__c oldRec = oldMap.get(rec.Id);

                if (oldRec != null && oldRec.invoice__c != null) {
                    invoiceIds.add(oldRec.invoice__c);
                }
            }
        }

        if (!invoiceIds.isEmpty()) {
            updateInvoiceTotals(invoiceIds);
        }
    }


    // DELETE
    public static void handleAfterDelete(List<payment__c> oldList) {

        Set<Id> invoiceIds = new Set<Id>();

        for (payment__c rec : oldList) {
            if (rec.invoice__c != null) {
                invoiceIds.add(rec.invoice__c);
            }
        }

        if (!invoiceIds.isEmpty()) {
            updateInvoiceTotals(invoiceIds);
        }
    }


    // COMMON METHOD (ROLL-UP + STATUS)
    public static void updateInvoiceTotals(Set<Id> invoiceIds) {

        Map<Id, Decimal> invToTotalMap = new Map<Id, Decimal>();

        // Aggregate total payments
        for (AggregateResult ar : [
            SELECT invoice__c invId, SUM(amount__c) total
            FROM payment__c
            WHERE invoice__c IN :invoiceIds
            GROUP BY invoice__c
        ]) {
            invToTotalMap.put(
                (Id) ar.get('invId'),
                (Decimal) ar.get('total')
            );
        }

        // Fetch invoices (FIXED: added invoice_amount__c)
        List<invoice__c> invList = [
            SELECT Id, paid_amount__c, status__c, invoice_amount__c
            FROM invoice__c
            WHERE Id IN :invoiceIds
        ];

        // Update paid amount + status
        for (invoice__c inv : invList) {

            Decimal paidAmount = invToTotalMap.containsKey(inv.Id)
                ? invToTotalMap.get(inv.Id)
                : 0;

            inv.paid_amount__c = paidAmount;

            // Safe total amount handling
            Decimal totalAmount = (inv.invoice_amount__c != null)
                ? inv.invoice_amount__c
                : 0;

            // STATUS LOGIC
            if (paidAmount == 0) {
                inv.status__c = 'Draft';
            }
            else if (paidAmount < totalAmount) {
                inv.status__c = 'Partially Paid';
            }
            else {
                inv.status__c = 'Paid';
            }
        }

        if (!invList.isEmpty()) {
            update invList;
        }
    }
}