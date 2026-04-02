import { LightningElement, track } from 'lwc';
import getExchangeRate from '@salesforce/apex/CurrencyAPIService.getExchangeRate';

export default class CurrencyConverter extends LightningElement {
    @track baseCurrency = 'USD';
    @track targetCurrency = 'INR';
    @track rate;

    handleBaseChange(event) {
        this.baseCurrency = event.target.value;
    }

    handleTargetChange(event) {
        this.targetCurrency = event.target.value;
    }

    getRate() {
        getExchangeRate({ baseCurrency: this.baseCurrency, targetCurrency: this.targetCurrency })
            .then(result => {
                this.rate = result;
            })
            .catch(error => {
                console.error('Error:', error);
            });
    }
}