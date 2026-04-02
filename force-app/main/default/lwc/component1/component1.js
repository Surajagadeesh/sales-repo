import { LightningElement, api } from 'lwc';

export default class Component1 extends LightningElement {

    message = 'public property';

    @api recordId;

}