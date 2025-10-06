import { LightningElement, track, api, wire } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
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

export default class Co_Address extends LightningElement {
    @api recordId; // WorkOrder Id passed from Flow
    
    @track isGroup1ReasonDisabled = false; // เปิดใช้งานได้ตลอด
    @track isGroup2ReasonDisabled = false; // เปิดใช้งานได้ตลอด
    @track isGroup3ReasonDisabled = false; // เปิดใช้งานได้ตลอด
    @track isGroup4ReasonDisabled = false; // เปิดใช้งานได้ตลอด
    @track isGroup5ReasonDisabled = false; // เปิดใช้งานได้ตลอด
    @track isGroup6ReasonDisabled = false; // เปิดใช้งานได้ตลอด

    // Selected values for each radio group (default to "Yes")
    @api group1Value ;
    @api group2Value ;
    @api group3Value ;
    @api group4Value ;
    @api group5Value ;
    @api group6Value ;

    // Input values from Flow - สำหรับ address fields
    @api addressType;           // ประเภทที่อยู่
    @api ownership;             // กรรมสิทธิ์ของสถานที่
    @api livingSince;           // ระยะเวลาที่อยู่อาศัย
    @api propertyConditionOptions; // ตัวเลือกสำหรับสภาพของสถานที่ (จาก Flow)
    @api residenceType;         // Legacy property - sync กับ residenceTypeValue
    @api residenceTypeOptions;  // ตัวเลือกสำหรับลักษณะของที่อยู่อาศัย (จาก Flow)
    @api residenceTypeValue;    // ค่าที่เลือกสำหรับลักษณะของที่อยู่อาศัย
    @api addressInfo;           // ข้อมูลที่อยู่
    @api phoneNumber;           // เบอร์โทรศัพท์
    @api applicationNumber;     // หมายเลขใบสมัคร
    @api applicantType;         // ประเภทลูกค้า
    @api workID;                // Work ID จาก Flow
    @api propertyConditionValue; // ค่าที่เลือกสำหรับสภาพของสถานที่
    @api livingWithWho;         // อาศัยอยู่กับใคร
    @api nearbyLandmarks;       // สถานที่สำคัญในบริเวณใกล้เคียง

    // address information from work order to be displayed in googla map page
    @api addressInfoGoogleMap = '';
    @api addressTypeGoogleMap = '';    

    // Living with whom options
    livingWithWhoOptions = [
        { label: '--None--', value: '' },
        { label: 'ญาติ', value: 'ญาติ' },
        { label: 'คู่สมรส', value: 'คู่สมรส' },
        { label: 'เพื่อน', value: 'เพื่อน' },
        { label: 'เพื่อนร่วมงาน', value: 'เพื่อนร่วมงาน' },
        { label: 'ลูกพี่ลูกน้อง', value: 'ลูกพี่ลูกน้อง' },
        { label: 'บุตร', value: 'บุตร' },
        { label: 'มารดา', value: 'มารดา' },
        { label: 'น้า', value: 'น้า' },
        { label: 'ตา', value: 'ตา' },
        { label: 'บิดา', value: 'บิดา' },
        { label: 'สามี', value: 'สามี' },
        { label: 'เหลน', value: 'เหลน' },
        { label: 'ลุง', value: 'ลุง' },
        { label: 'อา', value: 'อา' },
        { label: 'ภรรยา', value: 'ภรรยา' },
        { label: 'ยาย', value: 'ยาย' },
        { label: 'หลาน', value: 'หลาน' },
        { label: 'ย่า', value: 'ย่า' },
        { label: 'ปู่', value: 'ปู่' },
        { label: 'ป้า', value: 'ป้า' },
        { label: 'น้อง', value: 'น้อง' },
        { label: 'พี่', value: 'พี่' },
        { label: 'ลูกเลี้ยง', value: 'ลูกเลี้ยง' },
        { label: 'พ่อเลี้ยง', value: 'พ่อเลี้ยง' },
        { label: 'เจ้านาย', value: 'เจ้านาย' },
        { label: 'เพื่อนบ้าน', value: 'เพื่อนบ้าน' },
        { label: 'แม่เลี้ยง', value: 'แม่เลี้ยง' },
        { label: 'ลูกน้อง', value: 'ลูกน้อง' },
        { label: 'หัวหน้างาน', value: 'หัวหน้างาน' },
        { label: 'แม่ของคู่สมรส', value: 'แม่ของคู่สมรส' },
        { label: 'พ่อของคู่สมรส', value: 'พ่อของคู่สมรส' },
        { label: 'น้องของคู่สมรส', value: 'น้องของคู่สมรส' },
        { label: 'พี่ของคู่สมรส', value: 'พี่ของคู่สมรส' }
    ];
    @api membersCount;          // จำนวนสมาชิกที่อาศัยอยู่
    @api textareaGeneralValue1; // Reason for Group 1
    @api textareaGeneralValue2; // Reason for Group 2
    @api textareaGeneralValue3; // Reason for Group 3
    @api textareaGeneralValue4; // Reason for Group 4
    @api textareaGeneralValue5; // Reason for Group 5
    @api textareaGeneralValue6; // Reason for Group 6
    @api pageNum;               // Page number from Flow

    /** setting up lwc communication over flow screen */
    @wire(MessageContext)
    messageContext;
    workOrderRecord = {}; // dynamic object
    workOrderJson;
    
    label = {
        applicationNumber: APPLICATION_NUMBER,
        applicationType: APPLICATION_TYPE,
        investigationChecklist: INVESTIGATION_CHECKLIST,
        investigationResult: INVESTIGATION_RESULT,
        objectiveOfHP: OBJECTIVE_OF_HP,
        yes: YES,
        no: NO,
        canBeChecked: CAN_BE_CHECKED
    };

    connectedCallback() {
        if (this.recordId) {
            console.log('recordId: ', this.recordId);
            // Initialize with Id only
            this.workOrderRecord = { Id: this.recordId };
            this.workOrderJson = JSON.stringify(this.workOrderRecord);
        }
        
        // Debug: Check values from Flow
        console.log('🔍 Debug connectedCallback values:');
        console.log('- residenceTypeValue:', this.residenceTypeValue);
        console.log('- propertyConditionValue:', this.propertyConditionValue);
        console.log('- membersCount:', this.membersCount);
        console.log('- nearbyLandmarks:', this.nearbyLandmarks);
        console.log('- livingWithWho:', this.livingWithWho);
    }

    renderedCallback() {
        // Debug: Check values from Flow after render
        console.log('🔍 Debug renderedCallback values:');
        console.log('- residenceTypeValue:', this.residenceTypeValue);
        console.log('- propertyConditionValue:', this.propertyConditionValue);
        console.log('- membersCount:', this.membersCount);
        console.log('- nearbyLandmarks:', this.nearbyLandmarks);
        console.log('- livingWithWho:', this.livingWithWho);
    }

    publishWorkOrderUpdate() {
        this.workOrderJson = JSON.stringify(this.workOrderRecord);

        publish(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, {
            workOrderJson: this.workOrderJson
        });

        console.log('Published WorkOrder update:', this.workOrderJson);
    }

    // LWC radio options per group (using consistent values)
    get optionsGroup1() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }
    get optionsGroup2() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }
    get optionsGroup3() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }
    get optionsGroup4() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }
    get optionsGroup5() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }
    get optionsGroup6() {
        return [
            { label: this.label.yes, value: 'Yes' },
            { label: this.label.no, value: 'No'},
            { label: this.label.canBeChecked, value: 'Cannot Verify' }
        ];
    }

    // Handle radio button changes for all groups
    handleGroup1Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group1Value = selectedValue;
        this.isGroup1ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group1Value', this.group1Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['currently_residing_AddressInfo__c']: this.group1Value };
        this.publishWorkOrderUpdate();
    }

    handleGroup2Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group2Value = selectedValue;
        this.isGroup2ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group2Value', this.group2Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['CO_Result_Ownership__c']: this.group2Value };
        this.publishWorkOrderUpdate();
    }

    handleGroup3Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group3Value = selectedValue;
        this.isGroup3ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group3Value', this.group3Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Householder_Correctness_AddressInfo__c']: this.group3Value };
        this.publishWorkOrderUpdate();
    }

    handleGroup4Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group4Value = selectedValue;
        this.isGroup4ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group4Value', this.group4Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Address_is_Correct_AddressInfo__c']: this.group4Value };
        this.publishWorkOrderUpdate();
    }

    handleGroup5Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group5Value = selectedValue;
        this.isGroup5ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group5Value', this.group5Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Living_since_resident_AddressInfo__c']: this.group5Value };
        this.publishWorkOrderUpdate();
    }

    handleGroup6Change(event) {
        const selectedValue = event.detail?.value || event.target.value;
        this.group6Value = selectedValue;
        this.isGroup6ReasonDisabled = false; // เปิดใช้งานได้ตลอด
        
        // Dispatch to Flow
        this.dispatchFlowEvent('group6Value', this.group6Value);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Local_resident_AddressInfo__c']: this.group6Value };
        this.publishWorkOrderUpdate();
    }

    // Required logic - required only when "No" or "Cannot Verify" is selected
    get isGroup1ReasonRequired() {
        return this.group1Value === 'No' || this.group1Value === 'Cannot Verify';
    }

    get isGroup2ReasonRequired() {
        return this.group2Value === 'No' || this.group2Value === 'Cannot Verify';
    }

    get isGroup3ReasonRequired() {
        return this.group3Value === 'No' || this.group3Value === 'Cannot Verify';
    }

    get isGroup4ReasonRequired() {
        return this.group4Value === 'No' || this.group4Value === 'Cannot Verify';
    }

    get isGroup5ReasonRequired() {
        return this.group5Value === 'No' || this.group5Value === 'Cannot Verify';
    }

    get isGroup6ReasonRequired() {
        return this.group6Value === 'No' || this.group6Value === 'Cannot Verify';
    }

    // Show error messages only when required but empty
    get showGroup1Error() {
        return this.isGroup1ReasonRequired && (!this.textareaGeneralValue1 || this.textareaGeneralValue1.trim() === '');
    }

    get showGroup2Error() {
        return this.isGroup2ReasonRequired && (!this.textareaGeneralValue2 || this.textareaGeneralValue2.trim() === '');
    }

    get showGroup3Error() {
        return this.isGroup3ReasonRequired && (!this.textareaGeneralValue3 || this.textareaGeneralValue3.trim() === '');
    }

    get showGroup4Error() {
        return this.isGroup4ReasonRequired && (!this.textareaGeneralValue4 || this.textareaGeneralValue4.trim() === '');
    }

    get showGroup5Error() {
        return this.isGroup5ReasonRequired && (!this.textareaGeneralValue5 || this.textareaGeneralValue5.trim() === '');
    }

    get showGroup6Error() {
        return this.isGroup6ReasonRequired && (!this.textareaGeneralValue6 || this.textareaGeneralValue6.trim() === '');
    }

    // CSS classes for error states
    get group1ErrorClass() {
        return this.showGroup1Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group2ErrorClass() {
        return this.showGroup2Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group3ErrorClass() {
        return this.showGroup3Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group4ErrorClass() {
        return this.showGroup4Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group5ErrorClass() {
        return this.showGroup5Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    get group6ErrorClass() {
        return this.showGroup6Error ? 'slds-form-element slds-has-error slds-p-around_xx-small' : 'slds-form-element slds-p-around_xx-small';
    }

    // Property condition options - รับจาก Flow เท่านั้น
    get formattedPropertyConditionOptions() {
        console.log('🔍 Debug propertyConditionOptions:', this.propertyConditionOptions);
        console.log('🔍 Debug type:', typeof this.propertyConditionOptions);
        
        let options = [];
        
        // ถ้าเป็น String (JSON) ให้ parse เป็น Array
        if (typeof this.propertyConditionOptions === 'string' && this.propertyConditionOptions.trim()) {
            try {
                options = JSON.parse(this.propertyConditionOptions);
                console.log('🔍 Parsed options:', options);
            } catch (e) {
                console.error('❌ JSON Parse Error:', e);
                return [{ label: '--None--', value: '' }];
            }
        }
        // ถ้าเป็น Array อยู่แล้ว
        else if (Array.isArray(this.propertyConditionOptions)) {
            options = this.propertyConditionOptions;
        }
        
        // ถ้ามี options ให้ใช้
        if (options && Array.isArray(options) && options.length > 0) {
            return [
                { label: '--None--', value: '' },
                ...options
            ];
        }
        
        // ถ้าไม่มี options จาก Flow ให้ใช้ default options
        return [
            { label: '--None--', value: '' },
            { label: 'สภาพใหม่', value: 'สภาพใหม่' },
            { label: 'สภาพดี', value: 'สภาพดี' },
            { label: 'สภาพปานกลาง', value: 'สภาพปานกลาง' },
            { label: 'สภาพเก่า/ทรุดโทรม', value: 'สภาพเก่า/ทรุดโทรม' },
            { label: 'บ้านร้าง', value: 'บ้านร้าง' },
            { label: 'อื่น ๆ', value: 'อื่น ๆ' }
        ];
    }

    // Residence type options - รับจาก Flow เท่านั้น
    get formattedResidenceTypeOptions() {
        console.log('🔍 Debug residenceTypeOptions:', this.residenceTypeOptions);
        console.log('🔍 Debug type:', typeof this.residenceTypeOptions);
        
        let options = [];
        
        // ถ้าเป็น String (JSON) ให้ parse เป็น Array
        if (typeof this.residenceTypeOptions === 'string' && this.residenceTypeOptions.trim()) {
            try {
                options = JSON.parse(this.residenceTypeOptions);
                console.log('🔍 Parsed residence options:', options);
            } catch (e) {
                console.error('❌ JSON Parse Error:', e);
                return [{ label: '--None--', value: '' }];
            }
        }
        // ถ้าเป็น Array อยู่แล้ว
        else if (Array.isArray(this.residenceTypeOptions)) {
            options = this.residenceTypeOptions;
        }
        
        // ถ้ามี options ให้ใช้
        if (options && Array.isArray(options) && options.length > 0) {
            return [
                { label: '--None--', value: '' },
                ...options
            ];
        }
        
        // ถ้าไม่มี options จาก Flow ให้ใช้ default options
        return [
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
    }

      // --- Map New Window Controls ---
  @track mapWindow = null;
  @api selectedLatitude;
  @api selectedLongitude;
  @api distanceReason; // เหตุผลเมื่อระยะห่างเกิน 500 เมตร
  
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

    handlePropertyConditionChange(event) {
        this.propertyConditionValue = event.detail.value;
        console.log('Property condition selected:', this.propertyConditionValue);
        
        // Dispatch to Flow
        this.dispatchFlowEvent('propertyConditionValue', this.propertyConditionValue);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Resident_condition_AddressInfo__c']: this.propertyConditionValue };
        this.publishWorkOrderUpdate();
    }

    handleResidenceTypeChange(event) {
        this.residenceTypeValue = event.detail.value;
        this.residenceType = event.detail.value; // Sync กับ legacy property
        console.log('Residence type selected:', this.residenceTypeValue);
        
        // Dispatch to Flow
        this.dispatchFlowEvent('residenceTypeValue', this.residenceTypeValue);
        this.dispatchFlowEvent('residenceType', this.residenceType); // Legacy support
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Resident_type_AddressInfo__c']: this.residenceTypeValue };
        this.publishWorkOrderUpdate();
    }

    handleLivingWithWhoChange(event) {
        this.livingWithWho = event.detail.value;
        console.log('Living with who selected:', this.livingWithWho);
        
        // Dispatch to Flow
        this.dispatchFlowEvent('livingWithWho', this.livingWithWho);
        
        // publish work order update
        this.workOrderRecord = { ...this.workOrderRecord, ['Living_with_AddressInfo__c']: this.livingWithWho };
        this.publishWorkOrderUpdate();
    }

    // Handlers for reason textareas
    handleReasonChange(event) {
        const fieldName = event.target.dataset.field;
        const value = event.target.value;
        
        // Update the corresponding property
        this[fieldName] = value;
        
        // Dispatch to Flow
        this.dispatchFlowEvent(fieldName, value);
        
        // publish work order update based on field name
        let workOrderField = '';
        switch(fieldName) {
            case 'textareaGeneralValue1':
                workOrderField = 'Reason_CO_AddressInfo_currently_residing__c';
                break;
            case 'textareaGeneralValue2':
                workOrderField = 'Reason_CO_Address_Ownership__c';
                break;
            case 'textareaGeneralValue3':
                workOrderField = 'Reason_CO_AddressInfo_Householder_Correc__c';
                break;
            case 'textareaGeneralValue4':
                workOrderField = 'Reason_CO_AddressInfo_is_Correct_Address__c';
                break;
            case 'textareaGeneralValue5':
                workOrderField = 'Reason_CO_AddressInfo_Living_since__c';
                break;
            case 'textareaGeneralValue6':
                workOrderField = 'Reason_CO_AddressInfo_Local_resident__c';
                break;
        }
        
        if (workOrderField) {
            this.workOrderRecord = { ...this.workOrderRecord, [workOrderField]: value };
            this.publishWorkOrderUpdate();
        }
    }

    // Handlers for other input fields
    handleInputChange(event) {
        const fieldName = event.target.dataset.field;
        const value = event.target.value;
        
        // Update the corresponding property
        this[fieldName] = value;
        
        // Dispatch to Flow
        this.dispatchFlowEvent(fieldName, value);
        
        // publish work order update based on field name
        let workOrderField = '';
        switch(fieldName) {
            case 'membersCount':
                workOrderField = 'Number_of_family_members_AddressInfo__c';
                break;
            case 'nearbyLandmarks':
                workOrderField = 'Landmark_AddressInfo__c';
                break;
            // Add more field mappings as needed
        }
        
        if (workOrderField) {
            this.workOrderRecord = { ...this.workOrderRecord, [workOrderField]: value };
            this.publishWorkOrderUpdate();
        }
    }

    // Helper method to dispatch Flow events
    dispatchFlowEvent(fieldName, value) {
        const attributeChangeEvent = new FlowAttributeChangeEvent(fieldName, value);
        this.dispatchEvent(attributeChangeEvent);
    }
}