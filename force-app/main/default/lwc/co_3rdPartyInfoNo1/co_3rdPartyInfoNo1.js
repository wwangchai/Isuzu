import { LightningElement, track, api, wire } from 'lwc';
import APPLICATION_NUMBER from '@salesforce/label/c.Application_Number';
import APPLICATION_TYPE from '@salesforce/label/c.Application_Type';
import { publish, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';

export default class Co_3rdPartyInfoNo1 extends LightningElement {
  @api recordId; // WorkOrder Id passed from Flow
  
  // Header inputs (Flow inputs)
  @api applicationNumber = '';
  @api applicantType = '';
  
  // Labels
  label = {
    applicationNumber: APPLICATION_NUMBER,
    applicationType: APPLICATION_TYPE
  };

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
  
  // Left side inputs (Flow inputs)
  @api addressType = '';
  @api ownership = '';
  @api livingSince = '';
  @api residentType = '';
  @api addressInfo = '';
  @api phoneNumber = '';

  // Right side basic fields
  @api informantName = '';
  @api relationship = '';
  @api relationshipOther = '';

  // address information from work order to be displayed in googla map page
  @api addressInfoGoogleMap = '';
  @api addressTypeGoogleMap = '';
  
  // Relationship options
  relationshipOptions = [
    { label: '--None--', value: '' },
    { label: 'เพื่อนบ้าน', value: 'เพื่อนบ้าน' },
    { label: 'เพื่อนร่วมงาน', value: 'เพื่อนร่วมงาน' },
    { label: 'นิติบุคคลหมู่บ้าน/คอนโด', value: 'นิติบุคคลหมู่บ้าน/คอนโด' },
    { label: 'ผู้ใหญ่บ้าน', value: 'ผู้ใหญ่บ้าน' },
    { label: 'ฝายบุคคล', value: 'ฝายบุคคล' },
    { label: 'เจ้าของกิจการ', value: 'เจ้าของกิจการ' },
    { label: 'รปภ.', value: 'รปภ.' },
    { label: 'อื่นๆ(โปรดระบุ)', value: 'อื่นๆ(โปรดระบุ)' }
  ];

  // Radio groups and reasons
  @api groupWork = '';
  @api reasonWork = '';
  @api groupAddressCorrect = '';
  @api reasonAddressCorrect = '';
  @api groupPeriod = '';
  @api reasonPeriod = '';
  @api groupLocal = '';
  @api reasonLocal = '';

  // Selects
  @api typeOfPlace = '';
  @api placeCondition = '';
  typeOfPlaceOptions = [
    { label: '--None--', value: '' },
    { label: 'คอนโดหรือแมนชั่น', value: 'คอนโดหรือแมนชั่น' },
    { label: 'อาคารสำนักงาน', value: 'อาคารสำนักงาน' },
    { label: 'กึ่งไม้กึ่งคอนกรีต', value: 'กึ่งไม้กึ่งคอนกรีต' },
    { label: 'อาคารพาณิชย์', value: 'อาคารพาณิชย์' },
    { label: 'บ้านเดี่ยว', value: 'บ้านเดี่ยว' },
    { label: 'ทาวน์เฮาส์', value: 'ทาวน์เฮาส์' },
    { label: 'บ้านไม้', value: 'บ้านไม้' },
    { label: 'ปลูกสร้างชั่วคราว', value: 'ปลูกสร้างชั่วคราว' },
    { label: 'ห้องแถว', value: 'ห้องแถว' }
  ];
  placeConditionOptions = [
    { label: '--None--', value: '' },
    { label: 'สภาพใหม่', value: 'สภาพใหม่' },
    { label: 'สภาพดี', value: 'สภาพดี' },
    { label: 'สภาพปานกลาง', value: 'สภาพปานกลาง' },
    { label: 'สภาพเก่า/ทรุดโทรม', value: 'สภาพเก่า/ทรุดโทรม' },
    { label: 'บ้านร้าง', value: 'บ้านร้าง' },
    { label: 'อื่น ๆ', value: 'อื่น ๆ' }
  ];

  // Bottom textarea
  @api otherInfo3rdParty = '';

  // Map-related variables (same as co_Address)
  @api workID = '';                // Work ID from Flow
  @api pageNum = '';               // Page number from Flow
  @api selectedLatitude = '';      // Selected latitude from map
  @api selectedLongitude = '';     // Selected longitude from map  
  @api distanceReason = '';        // Reason when distance > 500m

  // Yes/No options
  ynOptions = [
    { label: 'ใช่', value: 'Yes' },
    { label: 'ไม่ใช่', value: 'No' },
    { label: 'ไม่สามารถตรวจสอบได้', value: 'Cannot Verify' }
  ];

  // Required logic and errors per group
  get isGroupWorkReasonRequired() { return this.groupWork === 'No' || this.groupWork === 'Cannot Verify'; }
  get isGroupAddressCorrectReasonRequired() { return this.groupAddressCorrect === 'No' || this.groupAddressCorrect === 'Cannot Verify'; }
  get isGroupPeriodReasonRequired() { return this.groupPeriod === 'No' || this.groupPeriod === 'Cannot Verify'; }
  get isGroupLocalReasonRequired() { return this.groupLocal === 'No' || this.groupLocal === 'Cannot Verify'; }

  get showGroupWorkError() { return this.isGroupWorkReasonRequired && !this.reasonWork; }
  get showGroupAddressCorrectError() { return this.isGroupAddressCorrectReasonRequired && !this.reasonAddressCorrect; }
  get showGroupPeriodError() { return this.isGroupPeriodReasonRequired && !this.reasonPeriod; }
  get showGroupLocalError() { return this.isGroupLocalReasonRequired && !this.reasonLocal; }

  // Show additional input when "อื่นๆ(โปรดระบุ)" is selected
  get showRelationshipOther() { return this.relationship === 'อื่นๆ(โปรดระบุ)'; }

  get groupWorkErrorClass() {
    return this.showGroupWorkError ? 'slds-form-element slds-has-error' : 'slds-form-element';
  }
  get groupAddressCorrectErrorClass() {
    return this.showGroupAddressCorrectError ? 'slds-form-element slds-has-error' : 'slds-form-element';
  }
  get groupPeriodErrorClass() {
    return this.showGroupPeriodError ? 'slds-form-element slds-has-error' : 'slds-form-element';
  }
  get groupLocalErrorClass() {
    return this.showGroupLocalError ? 'slds-form-element slds-has-error' : 'slds-form-element';
  }

  // Handlers
  handleGroupWorkChange(event) { 
    this.groupWork = event.detail.value;
    this.dispatchFlowEvent('groupWork', this.groupWork);
    
    // publish work order update
    this.workOrderRecord = { ...this.workOrderRecord, ['currently_residing_3rdN1__c']: this.groupWork };
    this.publishWorkOrderUpdate();
  }
  handleGroupAddressCorrectChange(event) { 
    this.groupAddressCorrect = event.detail.value;
    this.dispatchFlowEvent('groupAddressCorrect', this.groupAddressCorrect);
    
    // publish work order update
    this.workOrderRecord = { ...this.workOrderRecord, ['Address_is_Correct_3rdN1__c']: this.groupAddressCorrect };
    this.publishWorkOrderUpdate();
  }
  handleGroupPeriodChange(event) { 
    this.groupPeriod = event.detail.value;
    this.dispatchFlowEvent('groupPeriod', this.groupPeriod);
    
    // publish work order update
    this.workOrderRecord = { ...this.workOrderRecord, ['Living_since_resident_3rdN1__c']: this.groupPeriod };
    this.publishWorkOrderUpdate();
  }
  handleGroupLocalChange(event) { 
    this.groupLocal = event.detail.value;
    this.dispatchFlowEvent('groupLocal', this.groupLocal);
    
    // publish work order update
    this.workOrderRecord = { ...this.workOrderRecord, ['Local_resident_3rdN1__c']: this.groupLocal };
    this.publishWorkOrderUpdate();
  }

  handleReasonChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.detail.value;
    this.dispatchFlowEvent(field, this[field]);
    
    // publish work order update based on field name
    let workOrderField = '';
    switch(field) {
      case 'reasonWork':
        workOrderField = 'Reason_CO_3rdN1_currently_residing__c';
        break;
      case 'reasonAddressCorrect':
        workOrderField = 'Reason_CO_3rdN1_Address_is_Correct__c';
        break;
      case 'reasonPeriod':
        workOrderField = 'Reason_CO_3rdN1_Living_since__c';
        break;
      case 'reasonLocal':
        workOrderField = 'Reason_CO_3rdN1_Local_resident__c';
        break;
    }
    
    if (workOrderField) {
      this.workOrderRecord = { ...this.workOrderRecord, [workOrderField]: this[field] };
      this.publishWorkOrderUpdate();
    }
  }

  handleSelectChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.detail.value;
    this.dispatchFlowEvent(field, this[field]);
    
    // publish work order update based on field name
    let workOrderField = '';
    switch(field) {
      case 'typeOfPlace':
        workOrderField = 'Resident_type_3rdN1__c';
        break;
      case 'placeCondition':
        workOrderField = 'Resident_condition_3rdN1__c';
        break;
    }
    
    if (workOrderField) {
      this.workOrderRecord = { ...this.workOrderRecord, [workOrderField]: this[field] };
      this.publishWorkOrderUpdate();
    }
  }

  handleInputChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.target.value;
    this.dispatchFlowEvent(field, this[field]);
    
    // publish work order update based on field name
    let workOrderField = '';
    switch(field) {
      case 'informantName':
        workOrderField = 'Informant_s_name_3rdN1__c';
        break;
      case 'relationshipOther':
        workOrderField = 'Other_relationship_3rdN1__c';
        break;
      case 'otherInfo3rdParty':
        workOrderField = 'Additional_information_3rdN1__c';
        break;
    }
    
    if (workOrderField) {
      this.workOrderRecord = { ...this.workOrderRecord, [workOrderField]: this[field] };
      this.publishWorkOrderUpdate();
    }
  }

  handleRelationshipChange(event) {
    this.relationship = event.detail.value;
    console.log('Relationship selected:', this.relationship);
    
    // Clear the "other" field if a different relationship is selected
    if (this.relationship !== 'อื่นๆ(โปรดระบุ)') {
      this.relationshipOther = '';
      this.dispatchFlowEvent('relationshipOther', this.relationshipOther);
    }
    
    // Dispatch to Flow
    this.dispatchFlowEvent('relationship', this.relationship);
    
    // publish work order update
    this.workOrderRecord = { ...this.workOrderRecord, ['Relationship_with_Purchaser_3rdN1__c']: this.relationship };
    this.publishWorkOrderUpdate();
  }

  // Helper method to dispatch Flow events
  dispatchFlowEvent(fieldName, value) {
    const attributeChangeEvent = new CustomEvent('change', {
      detail: {
        name: fieldName,
        value: value
      }
    });
    this.dispatchEvent(attributeChangeEvent);
  }

  // --- Map New Window Controls (same as co_Address) ---
  @track mapWindow = null;
  
  handlePinMap() { 
    // Build URL for the map page
    const mapUrl = this.vfSrc;
    
    // Open new window
    this.mapWindow = window.open(
      mapUrl,
      'mapWindow',
      'width=1200,height=800,scrollbars=yes,resizable=yes,toolbar=no,menubar=no,location=no,status=no'
    );
    
    // Add message listener for coordinates from new window
    this.addMapMessageListener();
    
    // Monitor if window is closed manually
    this.monitorWindowClosure();
  }
  
  monitorWindowClosure() {
    if (this.mapWindow) {
      const checkClosed = setInterval(() => {
        if (this.mapWindow.closed) {
          clearInterval(checkClosed);
          this.removeMapMessageListener();
          this.mapWindow = null;
        }
      }, 1000);
    }
  }

  addMapMessageListener() {
    this.mapMessageHandler = this.handleMapMessage.bind(this);
    window.addEventListener('message', this.mapMessageHandler);
  }

  removeMapMessageListener() {
    if (this.mapMessageHandler) {
      window.removeEventListener('message', this.mapMessageHandler);
      this.mapMessageHandler = null;
    }
  }

  handleMapMessage(event) {
    // Validate message type and data
    if (event.data && event.data.type === 'mapCoordinates') {
      this.selectedLatitude = event.data.latitude;
      this.selectedLongitude = event.data.longitude;
      
      // Handle distance reason if provided
      if (event.data.reason !== undefined) {
        this.distanceReason = event.data.reason;
      }
      
      console.log('Received data from map:', {
        latitude: this.selectedLatitude,
        longitude: this.selectedLongitude,
        reason: this.distanceReason
      });
      
      // Dispatch to Flow
      this.dispatchFlowEvent('selectedLatitude', this.selectedLatitude);
      this.dispatchFlowEvent('selectedLongitude', this.selectedLongitude);
      this.dispatchFlowEvent('distanceReason', this.distanceReason);
    
    }
    
    // Handle window close message from map page
    if (event.data && event.data.type === 'closeMapWindow') {
      if (this.mapWindow && !this.mapWindow.closed) {
        this.mapWindow.close();
        this.mapWindow = null;
        this.removeMapMessageListener();
      }
    }
  }

  get vfSrc() {
    const params = new URLSearchParams({
      street: this.addressInfo || '',
      subdistrict: '',
      district: '',
      province: '',
      zipcode: '',
      addresstype: this.addressType || '',
      workID: this.workID || '',
      pageNum: this.pageNum || '',
      latitude: this.selectedLatitude || '',
      longitude: this.selectedLongitude || '',
      addressInfo: this.addressInfoGoogleMap || '',
      addresstype2: this.addressTypeGoogleMap || ''
    });
    // alert(params.toString());
    return `/apex/GoogleMapAddressPage?${params.toString()}`;
  }
}