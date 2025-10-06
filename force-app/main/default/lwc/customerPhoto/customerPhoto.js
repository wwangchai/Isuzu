import { LightningElement, api, wire } from 'lwc';
import getPhotoUrl from '@salesforce/apex/CustomerPhotoController.getPhotoUrl';

export default class CustomerPhoto extends LightningElement {
    @api recordId; // recordId will be automatically passed when placed on a record page
    photoUrl;

    @wire(getPhotoUrl, { workOrderId: '$recordId' })
    wiredPhotoUrl({ error, data }) {
        if (data) {
            this.photoUrl = data;
        } else if (error) {
            console.error('Error fetching photo URL', error);
        }
    }
}