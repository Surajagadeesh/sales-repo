import { LightningElement, wire, track } from 'lwc';
import checkoutCart from '@salesforce/apex/BikeShopController.checkoutCart';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BikeCart extends LightningElement {
    @track cartItems;
    @track total;
    @track error;

    checkout() {
        checkoutCart()
            .then(orderId => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Order placed successfully. Order Id: ' + orderId,
                    variant: 'success'
                }));
            })
            .catch(error => {
                this.error = error.body.message;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: this.error,
                    variant: 'error'
                }));
            });
    }
}