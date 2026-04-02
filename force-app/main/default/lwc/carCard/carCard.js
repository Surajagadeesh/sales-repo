import { LightningElement, api } from 'lwc';
export default class CarCard extends LightningElement {
  @api car;
  addToCart() { this.dispatchEvent(new CustomEvent('addtocart', { detail: this.car })); }
}