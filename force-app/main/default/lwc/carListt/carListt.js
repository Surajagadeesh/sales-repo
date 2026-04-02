import { LightningElement, wire, track } from 'lwc';
import getCars from '@salesforce/apex/CarController.getCars';

export default class CarList extends LightningElement {
    @track cars = [];

    @wire(getCars)
    wiredCars({ error, data }) {
        if (data) {
            this.cars = data;
        } else if (error) {
            console.error(error);
        }
    }

    handleAddToCart(event) {
        let carId = event.target.dataset.id;
        let cart = JSON.parse(localStorage.getItem('cars_cart')) || [];
        cart.push(carId);
        localStorage.setItem('cars_cart', JSON.stringify(cart));
        alert('Car added to cart!');
    }
}