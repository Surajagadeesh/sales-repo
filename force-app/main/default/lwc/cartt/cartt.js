import { LightningElement, track } from 'lwc';
import getCars from '@salesforce/apex/CarController.getCars';

export default class Cart extends LightningElement {
    @track cartItems = [];
    @track totalPrice = 0;

    connectedCallback() {
        let cart = JSON.parse(localStorage.getItem('cars_cart')) || [];
        if (cart.length) {
            getCars().then(data => {
                this.cartItems = data.filter(car => cart.includes(car.Id));
                this.totalPrice = this.cartItems.reduce((sum, car) => sum + car.Price__c, 0);
            });
        }
    }
}