import { LightningElement, track } from 'lwc';
import createOrder from '@salesforce/apex/OrderController.createOrder';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Cart extends LightningElement {
  @track items = [];

  connectedCallback() { this.load(); }

  load() {
    const raw = localStorage.getItem('carsCart');
    this.items = raw ? JSON.parse(raw) : [];
  }

  async handleCheckout() {
    // Map current user to Customer__c or pass User Id as customerId
    const customerId = this.getCustomerId();
    try {
      for (const it of this.items) {
        await createOrder({ customerId: customerId, carId: it.Id, qty: it.qty });
      }
      localStorage.removeItem('carsCart');
      this.load();
      this.dispatchEvent(new ShowToastEvent({ title:'Success', message:'Order(s) placed', variant:'success' }));
    } catch (err) {
      this.dispatchEvent(new ShowToastEvent({ title:'Error', message: err.body?err.body.message:err.message, variant:'error' }));
    }
  }

  getCustomerId() {
    // simple: return current user id or implement server lookup
    // For Experience Cloud, map User to Customer__c in a real app
    throw new Error('Map current user to Customer__c before checkout');
  }
}