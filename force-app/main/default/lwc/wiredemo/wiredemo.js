import { LightningElement, api, wire } from 'lwc';
import {getRecords, getFieldValue} from 'lightning/uiRecordApi';

import NAME_FIELD from '@salesforce/schema/Account.Name';l
import PHONE_FIELD from '@salesforce/schema/Account.Phone';

export default class Wiredemo extends LightningElement {

    @api recordId;

    @wire(getRecords, {recordId: '$recordId', fields: ['Account.Name','Account.Phone']})
    record;

    get name(){
        return this.record.data ? getFieldValue(this.record.data, Account.Name) : '';
    }
    get phone(){
        return this.record.data ? getFieldValue(this.record.data, Account.Phone) :'';
    }

}