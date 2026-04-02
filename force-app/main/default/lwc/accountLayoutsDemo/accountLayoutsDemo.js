import { LightningElement, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

// Fields for Compact Example
import NAME_FIELD from '@salesforce/schema/Account.Name';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';

// Account fields for Full Example
const FIELDS = [NAME_FIELD, PHONE_FIELD];

export default class AccountLayoutsDemo extends LightningElement {
    // 👇 Replace with any Account Id from your org
    recordId = '001XXXXXXXXXXXXXXX';

    compactAccount;
    fullAccount;

    // Compact: only specific fields
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredCompact({ data }) {
        if (data) {
            this.compactAccount = data;
        }
    }

    // Full: all fields from Page Layout
    @wire(getRecord, { recordId: '$recordId', layoutTypes: ['Full'], modes: ['View'] })
    wiredFull({ data }) {
        if (data) {
            this.fullAccount = data;
            console.log('Full Layout Data:', JSON.stringify(data));
        }
    }

    // Getters for Compact
    get compactName() {
        return this.compactAccount?.fields?.Name?.value;
    }
    get compactPhone() {
        return this.compactAccount?.fields?.Phone?.value;
    }

    // Getters for Full
    get fullName() {
        return this.fullAccount?.fields?.Name?.value;
    }
    get fullPhone() {
        return this.fullAccount?.fields?.Phone?.value;
    }
    get fullIndustry() {
        return this.fullAccount?.fields?.Industry?.value;
    }
    get fullRevenue() {
        return this.fullAccount?.fields?.AnnualRevenue?.value;
    }
    get fullWebsite() {
        return this.fullAccount?.fields?.Website?.value;
    }
}