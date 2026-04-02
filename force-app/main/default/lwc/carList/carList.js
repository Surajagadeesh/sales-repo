import { LightningElement, track } from 'lwc';
import getCars from '@salesforce/apex/CarController.getCars';

export default class CarList extends LightningElement {
  @track cars = [];
  searchTerm = '';

  connectedCallback() { this.loadCars(); }

  loadCars() {
    getCars({ searchTerm: this.searchTerm, limitSize: 100 })
      .then(res => this.cars = res)
      .catch(err => console.error(err));
  }

  handleSearch(e) {
    this.searchTerm = e.target.value;
    this.loadCars();
  }

  handleAddToCart(e) {
    const car = e.detail;
    const raw = localStorage.getItem('carsCart');
    const cart = raw ? JSON.parse(raw) : [];
    const existing = cart.find(x => x.Id === car.Id);
    if (existing) existing.qty++;
    else cart.push({ Id: car.Id, Name: car.Name, Price__c: car.Price__c, qty: 1 });
    localStorage.setItem('carsCart', JSON.stringify(cart));
    // Optionally show toast
  }
}