import { LightningElement, api } from 'lwc';

export default class CarCard extends LightningElement {
    @api car;

    handleAdd() {
        this.dispatchEvent(
            new CustomEvent('addtocart', { detail: this.car })
        );
    }
}