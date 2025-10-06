/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-29-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, track, api, wire } from 'lwc';
import GENERAL_INFORMATION from '@salesforce/label/c.General_Information';
import APPLICATION_NUMBER from '@salesforce/label/c.Application_Number';
import FOUND_CUSTOMER from '@salesforce/label/c.Found_Customer';
import RESULT from '@salesforce/label/c.Result';
import FOUND from '@salesforce/label/c.Found';
import NOT_FOUND from '@salesforce/label/c.Not_Found';
import REASON_NOT_FOUND_CUSTOMER from '@salesforce/label/c.Reason_Not_Found_Customer';
import REASON_PLACEHOLDER from '@salesforce/label/c.Reason_Placeholder';
import AMLO_RISK from '@salesforce/label/c.AMLO_Risk';
import AMLO_REASON from '@salesforce/label/c.AMLO_Reason';
import URL_GOOGLE_DRIVE from '@salesforce/label/c.URL_Google_Drive';
import APPLICATION_TYPE from '@salesforce/label/c.Application_Type';
import OFFICER_NAME from '@salesforce/label/c.Officer_Name';
import CUSTOMER_NAME from '@salesforce/label/c.Customer_Name';
import CUSTOMER_NICKNAME from '@salesforce/label/c.Customer_Nickname';
import INSPECTION_ADDRESS from '@salesforce/label/c.Inspection_Address';
import INSPECTION_LOCATION_TYPE from '@salesforce/label/c.Inspection_Location_Type';
import MOBILE_PHONE from '@salesforce/label/c.Mobile_Phone';
import BACKUP_PHONE from '@salesforce/label/c.Backup_Phone';
import CAR_MODEL from '@salesforce/label/c.Car_Model';
import DOWN_PAYMENT_AMOUNT from '@salesforce/label/c.Down_Payment_Amount';
import DOWN_PAYMENT_PERCENT from '@salesforce/label/c.Down_Payment_Percent';
import INSTALLMENT_AMOUNT from '@salesforce/label/c.Installment_Amount';
import NEXT_BUTTON from '@salesforce/label/c.Next_Button';
import RETRIEVE_FROM_API from '@salesforce/label/c.Retrieve_From_API';
import AUTO_RETRIEVE_SYSTEM from '@salesforce/label/c.Auto_Retrieve_System';
import AUTO_RETRIEVE_FA from '@salesforce/label/c.Auto_Retrieve_FA';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import { publish, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';

export default class Co_GeneralInfo extends LightningElement {
    @api recordId; // WorkOrder Id passed from Flow
    @api isCustomerFound; // default เป็นค่าว่าง
    @api isCustomerFoundString; // String version (พบ/ไม่พบ)
    // Input values from Flow
    @api applicationNumber = 'N/A'; // default value for testing
    @api applicantType = '';
    @api reasonNotFound;
    @api amloRisk;
    @api amloReason;
    @api officerName;
    @api customerName;
    @api customerNickname;
    @api inspectionAddress;
    @api inspectionLocationType;
    @api mobilePhone;
    @api backupPhone;
    @api carModel;
    @api downPaymentAmount;
    @api downPaymentPercent;
    @api installmentAmount;
    @api informationSource; // ข้อมูลจากใคร
    @api googleDriveUrl; // URL Google Drive
    @api googleMapUrl; // URL Google Map Link
    @api drawMapFileUrl; // URL Draw Map File Link
    @api customerImageUrl; // URL รูปภาพลูกค้า
    @api badgeNumber = 2837746; // ตัวเลขที่แสดงถัดจากหัวข้อ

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
    }

    publishWorkOrderUpdate() {
        this.workOrderJson = JSON.stringify(this.workOrderRecord);

        publish(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, {
            workOrderJson: this.workOrderJson
        });

        console.log('Published WorkOrder update:', this.workOrderJson);
    }

    handleChange(event) {
        const field = event.target.dataset.field;   // "testVar1" or "testVar2"
        const value = event.target.value;

        this[field] = value;

        // Add/update field
        const fieldApi = event.target.dataset.api;
        this.workOrderRecord = { ...this.workOrderRecord, [fieldApi]: value };
        this.publishWorkOrderUpdate();

        // Push the updated variable back to Flow
        this.dispatchEvent(new FlowAttributeChangeEvent(field, value));
    }
    /** end */

    // Custom Labels
    label = {
        generalInformation: GENERAL_INFORMATION,
        applicationNumber: APPLICATION_NUMBER,
        foundCustomer: FOUND_CUSTOMER,
        result: RESULT,
        found: FOUND,
        notFound: NOT_FOUND,
        reasonNotFoundCustomer: REASON_NOT_FOUND_CUSTOMER,
        reasonPlaceholder: REASON_PLACEHOLDER,
        amloRisk: AMLO_RISK,
        amloReason: AMLO_REASON,
        urlGoogleDrive: URL_GOOGLE_DRIVE,
        applicationType: APPLICATION_TYPE,
        officerName: OFFICER_NAME,
        customerName: CUSTOMER_NAME,
        customerNickname: CUSTOMER_NICKNAME,
        inspectionAddress: INSPECTION_ADDRESS,
        inspectionLocationType: INSPECTION_LOCATION_TYPE,
        mobilePhone: MOBILE_PHONE,
        backupPhone: BACKUP_PHONE,
        carModel: CAR_MODEL,
        downPaymentAmount: DOWN_PAYMENT_AMOUNT,
        downPaymentPercent: DOWN_PAYMENT_PERCENT,
        installmentAmount: INSTALLMENT_AMOUNT,
        nextButton: NEXT_BUTTON,
        retrieveFromAPI: RETRIEVE_FROM_API,
        autoRetrieveSystem: AUTO_RETRIEVE_SYSTEM,
        autoRetrieveFA: AUTO_RETRIEVE_FA
    };

    // ตัวเลือกสำหรับผลลัพธ์ (เลือกแทน toggle)
    resultOptions = [
        { label: '-- เลือก --', value: '' },
        { label: this.label.found, value: true },
        { label: this.label.notFound, value: false }
    ];

    handleResultSelect(event) {
        const value = event.detail.value;
        
        // ถ้าเลือกค่าว่าง ให้ set เป็น undefined
        if (value === '' || value === undefined || value === null) {
            this.isCustomerFound = undefined;
            this.isCustomerFoundString = undefined;
        } else {
            // combobox ส่งค่าเป็น string ให้แปลงเป็น boolean
            this.isCustomerFound = (value === true || value === 'true');
            
            // สร้างค่า String version
            this.isCustomerFoundString = this.isCustomerFound ? 'true' : 'false';
        }

        // Add/update field
        const fieldApi = event.target.dataset.api;
        this.workOrderRecord = { ...this.workOrderRecord, [fieldApi]: value };
        this.publishWorkOrderUpdate();

        // ส่งข้อมูลกลับไปยัง Flow ทั้ง Boolean และ String
        this.dispatchEvent(new FlowAttributeChangeEvent('isCustomerFound', this.isCustomerFound));
        this.dispatchEvent(new FlowAttributeChangeEvent('isCustomerFoundString', this.isCustomerFoundString));
    }

    // คำนวณว่า input ควร disabled หรือไม่
    get reasonInputDisabled() {
        return this.isCustomerFound === true; // ถ้าพบลูกค้า = true, จะ disable input
    }

    // Getter methods to handle null values from Flow
    get displayApplicationNumber() {
        return this.applicationNumber || '';
    }

    get displayReasonNotFound() {
        return this.reasonNotFound || '';
    }

    get displayAmloRisk() {
        return this.amloRisk || '';
    }

    get displayAmloReason() {
        return this.amloReason || '';
    }

    get displayOfficerName() {
        return this.officerName || '';
    }

    get displayCustomerName() {
        return this.customerName || '';
    }

    get displayCustomerNickname() {
        return this.customerNickname || '';
    }

    get displayInspectionAddress() {
        return this.inspectionAddress || '';
    }

    get displayInspectionLocationType() {
        return this.inspectionLocationType || '';
    }

    get displayMobilePhone() {
        return this.mobilePhone || '';
    }

    get displayBackupPhone() {
        return this.backupPhone || '';
    }

    get displayCarModel() {
        return this.carModel || '';
    }

    get displayDownPaymentAmount() {
        return this.downPaymentAmount || '';
    }

    get displayDownPaymentPercent() {
        return this.downPaymentPercent || '';
    }

    get displayInstallmentAmount() {
        return this.installmentAmount || '';
    }

    get displayBadgeNumber() {
        if (this.badgeNumber === undefined || this.badgeNumber === null) return '';
        const val = String(this.badgeNumber).trim();
        return val === '' ? '' : val;
    }

    get displayInformationSource() {
        return this.informationSource || '';
    }

    get displayGoogleDriveUrl() {
        return this.googleDriveUrl || '';
    }

    get displayGoogleMapUrl() {
        return this.googleMapUrl || '';
    }

    get displayDrawMapFileUrl() {
        return this.drawMapFileUrl || '';
    }

    get displayCustomerImageUrl() {
        return this.customerImageUrl || '';
    }
}