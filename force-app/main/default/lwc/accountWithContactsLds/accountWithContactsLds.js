import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { getRelatedListRecords } from 'lightning/uiRelatedListApi';

const ACCOUNT_FIELDS = ['Account.Name', 'Account.Phone'];

export default class AccountWithContactsLds extends LightningElement {
    @api recordId; // Account Id from record page
    account;
    contacts = [];

    columns = [
        { label: 'Last Name', fieldName: 'LastName' },
        { label: 'Email', fieldName: 'Email' }
    ];

    // Get Parent (Account)
    @wire(getRecord, { recordId: '$recordId', fields: ACCOUNT_FIELDS })
    wiredAccount({ data, error }) {
        if (data) {
            this.account = data;
        } else if (error) {
            console.error(error);
        }
    }

    // Get Children (Contacts related to Account)
    @wire(getRelatedListRecords, {
        parentRecordId: '$recordId',
        relatedListId: 'Contacts',
        fields: ['Contact.LastName', 'Contact.Email']
    })
    wiredContacts({ data, error }) {
        if (data) {
            this.contacts = data.records.map(rec => ({
                Id: rec.id,
                LastName: rec.fields.LastName.value,
                Email: rec.fields.Email?.value
            }));
        } else if (error) {
            console.error(error);
        }
    }
}