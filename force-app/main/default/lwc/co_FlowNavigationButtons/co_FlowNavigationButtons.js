/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-29-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, api, wire } from 'lwc';
import { FlowNavigationNextEvent, FlowNavigationBackEvent } from 'lightning/flowSupport';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { subscribe, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';
import saveWorkOrder from '@salesforce/apex/COScreenFlowButtonController.saveDraft';

import PREVIOUS_BUTTON from '@salesforce/label/c.PREVIOUS_BUTTON';
import SAVE_DRAFT_BUTTON from '@salesforce/label/c.SAVE_DRAFT_BUTTON';
import NEXT_BUTTON from '@salesforce/label/c.NEXT_BUTTON_2';
import SUBMIT_BUTTON from '@salesforce/label/c.SUBMIT_BUTTON';

export default class FlowNavigationButtons extends LightningElement {
    @api isEnablePrevious;
    @api isEnableSaveDraft;
    @api isEnableSubmit;
    @api isEnableFileUploadValidation;
    // @api recordId;
    // @api workOrderJson; // passed from Flow as JSON string
    workOrderRecord = {};
    workOrderJson;
    subscription = null;

    label = {
        PREVIOUS_BUTTON,
        SAVE_DRAFT_BUTTON,
        NEXT_BUTTON,
        SUBMIT_BUTTON
    };

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        // if (this.workOrderJson) {
        //     this.workOrderRecord = JSON.parse(this.workOrderJson);
        // }
    }

    renderedCallback() {
        // Subscribe once
        if (!this.subscription) {
            this.subscription = subscribe(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, (message) => {
                this.handleMessage(message);
            });
        }
    }

    handleMessage(message) {
        if (message?.workOrderJson) {
            try {
                this.workOrderJson = message.workOrderJson;
                this.workOrderRecord = JSON.parse(this.workOrderJson);
                console.log('Received updated WorkOrder JSON:', this.workOrderRecord);
            } catch (e) {
                console.error('Invalid JSON from message channel:', e);
            }
        } else if (message?.isAllRequiredUploaded) {
            console.log('isAllRequiredUploaded: ', message?.isAllRequiredUploaded);
        }
    }

    handlePrevious() {
        this.dispatchEvent(new FlowNavigationBackEvent());
    }

    async handleSaveDraft() {
        try {
            await saveWorkOrder({ workOrderJson: this.workOrderJson });
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Draft Saved',
                    message: 'Work Order saved successfully',
                    variant: 'success'
                })
            );
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || 'Error saving Work Order',
                    variant: 'error'
                })
            );
        }
    }

    handleNext() {
        if (this.isEnableFileUploadValidation) {
            // const isValid = false;
            // if (!isValid) {
            //     this.dispatchEvent(new ShowToastEvent({
            //         title: 'Validation Failed',
            //         message: 'Requied files are missing',
            //         variant: 'error'
            //     }));
            //     return;
            // }
        }
        this.dispatchEvent(new FlowNavigationNextEvent());
    }
}