/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-29-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, track, api, wire } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import AUTO_RETRIEVE_FA from '@salesforce/label/c.Auto_Retrieve_FA';
import CAR_USAGE_INFORMATION from '@salesforce/label/c.Car_Usage_Information';
import APPLICATION_NUMBER from '@salesforce/label/c.Application_Number';
import APPLICATION_TYPE from '@salesforce/label/c.Application_Type';
import INVESTIGATION_CHECKLIST from '@salesforce/label/c.Investigation_Checklist';
import INVESTIGATION_RESULT from '@salesforce/label/c.Investigation_Result';
import OBJECTIVE_OF_HP from '@salesforce/label/c.Objective_of_HP';
import YES from '@salesforce/label/c.Yes';
import NO from '@salesforce/label/c.No';
import CAN_BE_CHECKED from '@salesforce/label/c.Can_be_checked';
import { publish, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';

export default class Co_CarUsage extends LightningElement {
    @api recordId; // WorkOrder Id passed from Flow

    @track isParkingOtherDisabled = true;
    @track isParkingRentalDisabled = true;
    @track isGroup1ReasonDisabled = false; // สำหรับ textarea ของ group1 - เปิดใช้งานได้ตลอด
    @track isGroup2ReasonDisabled = false; // สำหรับ textarea ของ group2 - เปิดใช้งานได้ตลอด
    @track isGroup4ReasonDisabled = false; // สำหรับ textarea ของ group4 - เปิดใช้งานได้ตลอด

    // Input / Output values from Flow
    @api applicationNumber = '';
    @api applicantType = '';
    @api objectiveOfHP; // picklist value replacing textarea01Value
    @api textarea03Value; // textarea-id-03 (รถยนต์อื่นๆ)

    // Control disabled state of combobox
    @track isObjectiveDisabled = true;
    @api textarea04Value; // textarea-id-04 (บรรยากาศที่จอดรถ)
    @api textarea05Value; // textarea-id-05 (ค่าเช่าที่จอดรถ)
    @api textareaOtherValue; // other-parking-input (สถานที่จอดรถอื่นๆ)
    @api textareaGeneralValue1; // textarea ทั่วไปตัวที่ 1
    @api textareaGeneralValue2; // textarea ทั่วไปตัวที่ 2
    @api textareaGeneralValue3; // textarea ทั่วไปตัวที่ 3
    @api textareaGeneralValue4; // textarea ทั่วไปตัวที่ 4
    @api textareaGeneralValue5; // textarea ทั่วไปตัวที่ 5
    @api vehicleUserValue; // ผู้ใช้รถ (Vehicle User)
    @api selectedCarCount; // จำนวนรถที่เลือก
    // @api radioGroup1Value = 'Yes'; // Radio group 1 selection - default to "Yes"
    // @api radioGroup2Value = 'Yes'; // Radio group 2 selection - default to "Yes"
    // @api radioGroup4Value = 'Yes'; // Radio group 4 selection - default to "Yes"
    @api radioGroup1Value;
    @api radioGroup2Value;
    @api radioGroup4Value;
    @api radioGroup5Value; // Radio group 5 selection
    @api parkingTypeValue; // ประเภทของสถานที่จอดรถ

    label = {
        autoRetrieveFA: AUTO_RETRIEVE_FA,
        carUsageInformation: CAR_USAGE_INFORMATION,
        applicationNumber: APPLICATION_NUMBER,
        applicationType: APPLICATION_TYPE,
        investigationChecklist: INVESTIGATION_CHECKLIST,
        investigationResult: INVESTIGATION_RESULT,
        objectiveOfHP: OBJECTIVE_OF_HP,
        yes: YES,
        no: NO,
        canBeChecked: CAN_BE_CHECKED
    };

    parkingTypeOptions = [
        { label: 'ในบริเวณบ้าน', value: 'ในบริเวณบ้าน' },
        { label: 'ริมถนน', value: 'ริมถนน' },
        { label: 'ที่จอดรถเช่า', value: 'ที่จอดรถเช่า' },
        { label: 'ที่ทำงาน', value: 'ที่ทำงาน' },
        { label: 'อื่นๆ', value: 'อื่นๆ' }
    ];

    /** setting up lwc communication over flow screen */
    @wire(MessageContext)
    messageContext;
    workOrderRecord = {}; // dynamic object
    workOrderJson;

    connectedCallback() {
        if (this.recordId) {
            console.log('recordId: ', this.recordId);
            // Initialize with Id only
            this.workOrderRecord = { Id: this.recordId };
            this.workOrderJson = JSON.stringify(this.workOrderRecord);
        }
        
        // Check initial parking type value and set textarea visibility
        this.updateParkingTextareaVisibility();
    }

    updateParkingTextareaVisibility() {
        // Control "อื่นๆ" textarea
        this.isParkingOtherDisabled = this.parkingTypeValue !== 'อื่นๆ';
        
        // Control "ที่จอดรถเช่า" textarea  
        this.isParkingRentalDisabled = this.parkingTypeValue !== 'ที่จอดรถเช่า';
    }

    publishWorkOrderUpdate() {
        this.workOrderJson = JSON.stringify(this.workOrderRecord);

        publish(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, {
            workOrderJson: this.workOrderJson
        });

        console.log('Published WorkOrder update:', this.workOrderJson);
    }
    /** end */

    // Picklist options for Objective of HP
    get objectiveOfHPOptions() {
        return [
            { label: '--None--', value: '' },
            { label: 'ใช้ส่วนตัว/For private use', value: 'personal_use' },
            { label: 'ใช้ในธุรกิจ/For business use', value: 'business_use' },
        ];
    }

    // Options for car count select
    get carCountOptions() {
        return [
            { label: '--None--', value: '' },
            { label: '0', value: '0' },
            { label: '1', value: '1' },
            { label: '2', value: '2' },
            { label: '3', value: '3' },
            { label: '4', value: '4' },
        ];
    }

    

    // Getter to check if car details textarea should be shown
    get shouldShowCarDetails() {
        return this.selectedCarCount &&
            this.selectedCarCount !== '' &&
            this.selectedCarCount !== '0';
    }

    // Handle car count select change
    handleCarCountChange(event) {
        this.selectedCarCount = event.detail.value;

        // Clear textarea when hiding it
        if (!this.shouldShowCarDetails) {
            this.textarea03Value = '';
            this.dispatchFlowEvent('textarea03Value', this.textarea03Value);
        }

        // Dispatch to Flow
        this.dispatchFlowEvent('selectedCarCount', this.selectedCarCount);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Other_Cars__c']: this.selectedCarCount };
        this.publishWorkOrderUpdate();
    }

    // When receiving value from Flow, keep both properties in sync
    renderedCallback() {
        if (this.textarea01Value && this.textarea01Value !== this.objectiveOfHP) {
            this.objectiveOfHP = this.textarea01Value;
        }
    }

    handleParkingTypeChange(event) {
        const selectedValue = event.detail.value;
        this.parkingTypeValue = selectedValue;

        // Update textarea visibility
        this.updateParkingTextareaVisibility();

        // Clear textareas when hiding them
        if (this.isParkingOtherDisabled) {
            this.textareaOtherValue = '';
        }

        if (this.isParkingRentalDisabled) {
            this.textarea05Value = '';
        }

        // Dispatch to Flow
        this.dispatchFlowEvent('parkingTypeValue', this.parkingTypeValue);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Type_of_parking_area__c']: this.parkingTypeValue };
        this.publishWorkOrderUpdate();
    }

    // Handle radio button change for group1
    handleGroup1Change(event) {
        const selectedValue = event.target.value;
        this.radioGroup1Value = selectedValue;

        // Always enable textarea when any option is selected
        this.isGroup1ReasonDisabled = false;

        // Dispatch to Flow
        this.dispatchFlowEvent('radioGroup1Value', this.radioGroup1Value);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['CO_Result_Objective_of_HP__c']: this.radioGroup1Value };
        this.publishWorkOrderUpdate();
    }

    // Handle radio button change for group2
    handleGroup2Change(event) {
        const selectedValue = event.target.value;
        this.radioGroup2Value = selectedValue;

        // Always enable textarea when any option is selected
        this.isGroup2ReasonDisabled = false;

        // Dispatch to Flow
        this.dispatchFlowEvent('radioGroup2Value', this.radioGroup2Value);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['CO_Result_Vehicle_usage_area__c']: this.radioGroup2Value };
        this.publishWorkOrderUpdate();
    }

    // Handle radio button change for group4
    handleGroup4Change(event) {
        const selectedValue = event.target.value;
        this.radioGroup4Value = selectedValue;

        // Always enable textarea when any option is selected
        this.isGroup4ReasonDisabled = false;

        // Dispatch to Flow
        this.dispatchFlowEvent('radioGroup4Value', this.radioGroup4Value);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['CO_Result_Real_User__c']: this.radioGroup4Value };
        this.publishWorkOrderUpdate();
    }

    // Required logic - required only when "No" or "Cannot Verify" is selected
    get isGroup1ReasonRequired() {
        return this.radioGroup1Value === 'No' || this.radioGroup1Value === 'Cannot Verify';
    }

    get isGroup2ReasonRequired() {
        return this.radioGroup2Value === 'No' || this.radioGroup2Value === 'Cannot Verify';
    }

    get isGroup4ReasonRequired() {
        return this.radioGroup4Value === 'No' || this.radioGroup4Value === 'Cannot Verify';
    }

    // Show error message only when required but empty
    get showGroup1Error() {
        return this.isGroup1ReasonRequired && (!this.textareaGeneralValue1 || this.textareaGeneralValue1.trim() === '');
    }

    get showGroup2Error() {
        return this.isGroup2ReasonRequired && (!this.textareaGeneralValue3 || this.textareaGeneralValue3.trim() === '');
    }

    get showGroup4Error() {
        return this.isGroup4ReasonRequired && (!this.textareaGeneralValue5 || this.textareaGeneralValue5.trim() === '');
    }

    // Handle reason changes
    handleReasonChange(event) {
        const fieldId = event.target.dataset.field || event.target.dataset.id;
        const value = event.target.value;

        if (fieldId === 'textareaGeneralValue1') {
            this.textareaGeneralValue1 = value;
            this.dispatchFlowEvent('textareaGeneralValue1', this.textareaGeneralValue1);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Reason_CO_CarUsage_Objective_of_HP__c']: this.textareaGeneralValue1 };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textareaGeneralValue3') {
            this.textareaGeneralValue3 = value;
            this.dispatchFlowEvent('textareaGeneralValue3', this.textareaGeneralValue3);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Reason_CO_CarUsage_Vehicle_usage_area__c']: this.textareaGeneralValue3 };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textareaGeneralValue4') {
            this.textareaGeneralValue4 = value;
            this.dispatchFlowEvent('textareaGeneralValue4', this.textareaGeneralValue4);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Parking_place__c']: this.textareaGeneralValue4 };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textareaGeneralValue5') {
            this.textareaGeneralValue5 = value;
            this.dispatchFlowEvent('textareaGeneralValue5', this.textareaGeneralValue5);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Reason_CO_CarUsage_Real_User__c']: this.textareaGeneralValue5 };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textareaOtherValue') {
            this.textareaOtherValue = value;
            this.dispatchFlowEvent('textareaOtherValue', this.textareaOtherValue);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Type_of_Parking_Area_Other__c']: this.textareaOtherValue };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textarea05Value') {
            this.textarea05Value = value;
            this.dispatchFlowEvent('textarea05Value', this.textarea05Value);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Parking_area_rent_price__c']: this.textarea05Value };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textarea03Value') {
            this.textarea03Value = value;
            this.dispatchFlowEvent('textarea03Value', this.textarea03Value);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Brand_of_car__c']: this.textarea03Value };
            this.publishWorkOrderUpdate();
        } else if (fieldId === 'textarea04Value') {
            this.textarea04Value = value;
            this.dispatchFlowEvent('textarea04Value', this.textarea04Value);

            // publish work order update
            this.workOrderRecord = { ...this.workOrderRecord, ['Describe_The_Parking_Location__c']: this.textarea04Value };
            this.publishWorkOrderUpdate();
        }
    }

    // Handle radio button change for group5
    handleGroup5Change(event) {
        const selectedValue = event.target.value;
        this.radioGroup5Value = selectedValue;

        // Dispatch to Flow
        this.dispatchFlowEvent('radioGroup5Value', this.radioGroup5Value);

        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Parking_place__c']: this.radioGroup5Value };
        this.publishWorkOrderUpdate();
    }

    // CSS classes for error states
    get group1ErrorClass() {
        return this.showGroup1Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group2ErrorClass() {
        return this.showGroup2Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group4ErrorClass() {
        return this.showGroup4Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    // Helper method to dispatch Flow events
    dispatchFlowEvent(fieldName, value) {
        const attributeChangeEvent = new FlowAttributeChangeEvent(fieldName, value);
        this.dispatchEvent(attributeChangeEvent);
    }

    /** getter radio value for rendering */
    get isRadioGroup1YesSelected() {
        return this.radioGroup1Value === 'Yes';
    }
    get isRadioGroup1NoSelected() {
        return this.radioGroup1Value === 'No';
    }
    get isRadioGroup1CannotVerifySelected() {
        return this.radioGroup1Value === 'Cannot Verify';
    }
    get isRadioGroup2YesSelected() {
        return this.radioGroup2Value === 'Yes';
    }
    get isRadioGroup2NoSelected() {
        return this.radioGroup2Value === 'No';
    }
    get isRadioGroup2CannotVerifySelected() {
        return this.radioGroup2Value === 'Cannot Verify';
    }
    get isRadioGroup4YesSelected() {
        return this.radioGroup4Value === 'Yes';
    }
    get isRadioGroup4NoSelected() {
        return this.radioGroup4Value === 'No';
    }
    get isRadioGroup4CannotVerifySelected() {
        return this.radioGroup4Value === 'Cannot Verify';
    }
    get isRadioGroup5YesSelected() {
        return this.radioGroup5Value === 'Yes';
    }
    get isRadioGroup5NoSelected() {
        return this.radioGroup5Value === 'No';
    }
    get isRadioGroup5CannotVerifySelected() {
        return this.radioGroup5Value === 'Cannot Verify';
    }
    /** end */
}