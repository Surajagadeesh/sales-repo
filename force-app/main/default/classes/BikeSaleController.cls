public with sharing class BikeSaleController {

    // ---------------- 1) Get all bikes ----------------
    @AuraEnabled(cacheable=true)
    public static List<Bike__c> getAllBikes() {
        return [
            SELECT Id, Name, Brand_Bike__c, Model_Bike__c, Price_Bike__c, Stock_Bike__c, Image_URL_Bike__c
            FROM Bike__c
            ORDER BY CreatedDate DESC
            LIMIT 50
        ];
    }

    // ---------------- 2) Add bike to cart ----------------
    @AuraEnabled
    public static void addToBikeCart(Id bikeId, Integer qty) {
        if (qty == null || qty <= 0) qty = 1;
        Id userId = UserInfo.getUserId();

        // find or create cart
        List<BikeCart__c> carts = [SELECT Id FROM BikeCart__c WHERE User__c = :userId LIMIT 1];
        BikeCart__c userCart;
        if (carts.isEmpty()) {
            userCart = new BikeCart__c(User__c = userId, Total_Amount_Bike__c = 0);
            insert userCart;
        } else {
            userCart = carts[0];
        }

        // check if bike already in cart
        List<BikeCartItem__c> existing = [
            SELECT Id, Quantity_Bike__c
            FROM BikeCartItem__c
            WHERE BikeCart__c = :userCart.Id AND Bike__c = :bikeId
            LIMIT 1
        ];

        if (!existing.isEmpty()) {
            BikeCartItem__c item = existing[0];
            item.Quantity_Bike__c = (item.Quantity_Bike__c == null ? 0 : item.Quantity_Bike__c) + qty;
            update item;
        } else {
            BikeCartItem__c item = new BikeCartItem__c(
                BikeCart__c = userCart.Id,
                Bike__c = bikeId,
                Quantity_Bike__c = qty
            );
            insert item;
        }

        recalcCartTotal(userCart.Id);
    }

    // ---------------- 3) Checkout ----------------
    @AuraEnabled
    public static Id checkoutCart() {
        Id userId = UserInfo.getUserId();

        List<BikeCart__c> carts = [
            SELECT Id, Total_Amount_Bike__c,
                (SELECT Id, Bike__c, Bike__r.Name, Bike__r.Price_Bike__c, Quantity_Bike__c
                 FROM BikeCartItems__r)
            FROM BikeCart__c
            WHERE User__c = :userId
            LIMIT 1
        ];

        if (carts.isEmpty()) {
            throw new AuraHandledException('Cart is empty.');
        }

        BikeCart__c cart = carts[0];
        if (cart.BikeCartItems__r == null || cart.BikeCartItems__r.isEmpty()) {
            throw new AuraHandledException('No items in cart.');
        }

        // create order
        BikeOrder__c orderRec = new BikeOrder__c(
            User__c = userId,
            Total_Amount_Bike__c = cart.Total_Amount_Bike__c,
            Status_Bike__c = 'Confirmed'
        );
        insert orderRec;

        // create order items
        List<BikeOrderItem__c> orderItems = new List<BikeOrderItem__c>();
        for (BikeCartItem__c ci : cart.BikeCartItems__r) {
            orderItems.add(new BikeOrderItem__c(
                BikeOrder__c = orderRec.Id,
                Bike__c = ci.Bike__c,
                Quantity_Bike__c = ci.Quantity_Bike__c,
                Price_Bike__c = ci.Bike__r.Price_Bike__c
            ));
        }
        insert orderItems;

        // clear cart
        delete cart.BikeCartItems__r;
        cart.Total_Amount_Bike__c = 0;
        update cart;

        // send confirmation email with PDF
        sendOrderEmail(orderRec.Id);

        return orderRec.Id;
    }

    // ---------------- 4) Helper: Recalculate cart total ----------------
    @AuraEnabled
    public static void recalcCartTotal(Id cartId) {
        Decimal total = 0;
        List<BikeCartItem__c> items = [
            SELECT Quantity_Bike__c, Bike__r.Price_Bike__c
            FROM BikeCartItem__c
            WHERE BikeCart__c = :cartId
        ];
        for (BikeCartItem__c ci : items) {
            Decimal price = (ci.Bike__r.Price_Bike__c != null) ? ci.Bike__r.Price_Bike__c : 0;
            Decimal qty = (ci.Quantity_Bike__c != null) ? ci.Quantity_Bike__c : 0;
            total += price * qty;
        }
        update new BikeCart__c(Id = cartId, Total_Amount_Bike__c = total);
    }

    // ---------------- 5) Helper: Send email with PDF ----------------
    private static void sendOrderEmail(Id orderId) {
        // generate PDF
        PageReference pdfPage = Page.BikeOrderInvoice; // Make sure VF page exists
        pdfPage.getParameters().put('id', orderId);
        Blob pdfBlob = pdfPage.getContentAsPDF();

        // build email
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(UserInfo.getUserId());
        mail.setSaveAsActivity(false);
        mail.setSubject('Thanks for your Bike Order');
        mail.setPlainTextBody('Thank you for buying from Bike Shop! Please find your invoice attached.');

        // attach PDF
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName('BikeInvoice.pdf');
        attachment.setBody(pdfBlob);
        attachment.setContentType('application/pdf');
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }

    // ---------------- 6) Get cart items ----------------
    @AuraEnabled(cacheable=true)
    public static List<BikeCartItem__c> getCartItems() {
        Id userId = UserInfo.getUserId();

        List<BikeCart__c> carts = [
            SELECT Id,
                (SELECT Id, Bike__c, Bike__r.Name, Bike__r.Brand_Bike__c, Bike__r.Model_Bike__c,
                        Bike__r.Price_Bike__c, Bike__r.Image_URL_Bike__c, Quantity_Bike__c
                 FROM BikeCartItems__r)
            FROM BikeCart__c
            WHERE User__c = :userId
            LIMIT 1
        ];

        if (carts.isEmpty()) {
            return new List<BikeCartItem__c>();
        }

        return carts[0].BikeCartItems__r;
    }

    // ---------------- 7) Get user orders ----------------
    @AuraEnabled(cacheable=true)
    public static List<BikeOrder__c> getUserOrders() {
        Id userId = UserInfo.getUserId();
        return [
            SELECT Id, Total_Amount_Bike__c, Status_Bike__c, CreatedDate
            FROM BikeOrder__c
            WHERE User__c = :userId
            ORDER BY CreatedDate DESC
        ];
    }

    // ---------------- 8) Update cart item quantity ----------------
    @AuraEnabled
    public static void updateCartItemQuantity(Id cartItemId, Integer qty) {
        if (qty == null || qty <= 0) qty = 1;
        BikeCartItem__c item = [SELECT Id, Quantity_Bike__c, BikeCart__c FROM BikeCartItem__c WHERE Id = :cartItemId LIMIT 1];
        item.Quantity_Bike__c = qty;
        update item;

        // Recalculate cart total
        recalcCartTotal(item.BikeCart__c);
    }
}