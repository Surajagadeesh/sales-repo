import { LightningElement, wire } from 'lwc';
import { getListUi } from 'lightning/uiListApi';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';

export default class AccountTilesLds extends LightningElement {
    accounts = [];
    error;

    // Get Accounts from the "All Accounts" List View
    @wire(getListUi, { objectApiName: ACCOUNT_OBJECT, listViewApiName: 'AllAccounts' })
    wiredListView({ error, data }) {
        if (data) {
            this.error = undefined;
            this.accounts = data.records.records.map(acc => ({
                Id: acc.id,
                Name: acc.fields.Name.value,
                Phone: acc.fields.Phone?.value,
                Industry: acc.fields.Industry?.value
            }));
        } else if (error) {
            this.error = error;
            this.accounts = [];
        }
    }
}