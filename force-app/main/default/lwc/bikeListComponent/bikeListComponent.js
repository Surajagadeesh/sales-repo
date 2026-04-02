import { LightningElement, track, wire } from 'lwc';
import getAllBikes from '@salesforce/apex/BikeShopController.getAllBikes';
import addToBikeCart from '@salesforce/apex/BikeShopController.addToBikeCart';
import checkoutCart from '@salesforce/apex/BikeShopController.checkoutCart';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BikeList extends LightningElement {
    @track bikes = [];
    @track selectedBike;
    @track isModalOpen = false;

    @wire(getAllBikes)
    wiredBikes({ data, error }) {
        if (data) this.bikes = data;
        if (error) console.error(error);
    }

    openModal(event) {
        const id = event.currentTarget.dataset.id;
        this.selectedBike = this.bikes.find(b => b.Id === id);
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleAddToCart() {
        addToBikeCart({ bikeId: this.selectedBike.Id, qty: 1 })
            .then(() => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Added',
                    message: `${this.selectedBike.Name} added to cart`,
                    variant: 'success'
                }));
                this.closeModal();
            })
            .catch(err => console.error(err));
    }

    handleOrderNow() {
        checkoutCart()
            .then(() => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Order placed! A confirmation email has been sent.',
                    variant: 'success'
                }));
                this.closeModal();
            })
            .catch(err => console.error(err));
    }
}