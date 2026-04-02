import { LightningElement, track } from 'lwc';
import getAllBikes from '@salesforce/apex/BikeSaleController.getAllBikes';
import addToBikeCart from '@salesforce/apex/BikeSaleController.addToBikeCart';
import getCartItems from '@salesforce/apex/BikeSaleController.getCartItems';
import checkoutCart from '@salesforce/apex/BikeSaleController.checkoutCart';
import getUserOrders from '@salesforce/apex/BikeSaleController.getUserOrders';
import updateCartItemQuantity from '@salesforce/apex/BikeSaleController.updateCartItemQuantity';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BikeShopPage extends LightningElement {
    @track bikes = [];
    @track cartItems = [];
    @track orders = [];
    @track totalAmount = 0;
    @track isLoadingBikes = true;
    cartQtyMap = {};

    connectedCallback() {
        this.loadBikes();
        this.loadCart();
        this.loadOrders();
    }

    // ---------------- Bikes ----------------
    loadBikes() {
        this.isLoadingBikes = true;
        getAllBikes()
            .then(result => {
                this.bikes = result;
                this.isLoadingBikes = false;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
                this.isLoadingBikes = false;
            });
    }

    handleQtyChange(event) {
        const bikeId = event.target.dataset.id;
        this.cartQtyMap[bikeId] = parseInt(event.target.value, 10);
    }

    handleAddToCart(event) {
        const bikeId = event.target.dataset.id;
        const qty = this.cartQtyMap[bikeId] || 1;

        addToBikeCart({ bikeId: bikeId, qty: qty })
            .then(() => {
                this.showToast('Success', 'Bike added to cart', 'success');
                this.loadCart();
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    // ---------------- Cart ----------------
    loadCart() {
        getCartItems()
            .then(result => {
                this.cartItems = result;
                this.calculateTotal();
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    handleCartQtyChange(event) {
        const cartItemId = event.target.dataset.id;
        const qty = parseInt(event.target.value, 10) || 1;

        updateCartItemQuantity({ cartItemId, qty })
            .then(() => {
                this.loadCart();
                this.showToast('Success', 'Cart updated successfully', 'success');
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    calculateTotal() {
        this.totalAmount = this.cartItems.reduce((sum, item) => {
            return sum + ((item.Bike__r.Price_Bike__c || 0) * (item.Quantity_Bike__c || 0));
        }, 0);
    }

    get cartItemsWithTotal() {
        return this.cartItems.map(item => ({
            ...item,
            totalPrice: (item.Bike__r.Price_Bike__c || 0) * (item.Quantity_Bike__c || 0)
        }));
    }

    handleCheckout() {
        checkoutCart()
            .then(orderId => {
                this.showToast('Success', 'Order placed successfully!', 'success');
                this.loadCart();
                this.loadOrders();
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    get cartEmpty() {
        return !this.cartItems || this.cartItems.length === 0;
    }

    // ---------------- Orders ----------------
    loadOrders() {
        getUserOrders()
            .then(result => {
                this.orders = result;
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    get ordersEmpty() {
        return !this.orders || this.orders.length === 0;
    }

    // ---------------- Toast ----------------
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}