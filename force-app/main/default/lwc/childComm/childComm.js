import { LightningElement, api } from 'lwc';

export default class ChildComp extends LightningElement {
    @api message; // primitive data from parent
    @api count;   // number data from parent
}