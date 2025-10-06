/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-29-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, api, track, wire } from 'lwc';
import APPLICATION_NUMBER from '@salesforce/label/c.Application_Number';
import APPLICATION_TYPE from '@salesforce/label/c.Application_Type';
import { publish, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';

export default class Co_Comment extends LightningElement {
  @api recordId; // WorkOrder Id passed from Flow
  // Header inputs (Flow inputs)
  @api applicationNumber = '';
  @api applicantType = '';
  @api stepNumber = '';

  // Labels
  label = {
    applicationNumber: APPLICATION_NUMBER,
    applicationType: APPLICATION_TYPE
  };

  // Inputs (bindable from Flow)
  @api checkerResult = '';
  @api coComment = '';
  @api incomeAssessmentComment = '';
  @api doubtPoint = '';
  @api doubtDetail = '';

  checkerOptions = [
    { label: 'ดีมาก (Very good)', value: 'ดีมาก (Very good)' },
    { label: 'ดี (Good)', value: 'ดี (Good)' },
    { label: 'พอใช้ (Fair)', value: 'พอใช้ (Fair)' },
    { label: 'ระมัดระวัง (Caution)', value: 'ระมัดระวัง (Caution)' },
    { label: 'ปฏิเสธ (Reject)', value: 'ปฏิเสธ (Reject)' }
  ];

  doubtPointOptions = [
    { label: '--None--', value: '' },
    { label: 'ไม่พบ', value: 'ไม่พบ' },
    { label: 'บ้านร้าง', value: 'บ้านร้าง' },
    { label: 'ตอบคำถาม/ให้ข้อมูลไม่ได้', value: 'ตอบคำถาม/ให้ข้อมูลไม่ได้' },
    { label: 'เสพยา', value: 'เสพยา' },
    { label: 'ไม่ให้ความร่วมมือในการตรวจสอบ', value: 'ไม่ให้ความร่วมมือในการตรวจสอบ' },
    { label: 'เช่าซื้อแทน', value: 'เช่าซื้อแทน' },
    { label: 'ข้อมูลเท็จหรือเจตนาปกปิดข้อมูล', value: 'ข้อมูลเท็จหรือเจตนาปกปิดข้อมูล' },
    { label: 'มีบุคลิกท่าทางส่อพิรุธ', value: 'มีบุคลิกท่าทางส่อพิรุธ' },
    { label: 'อื่น ๆ โปรดระบุ', value: 'อื่น ๆ โปรดระบุ' }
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
  }

  publishWorkOrderUpdate() {
    this.workOrderJson = JSON.stringify(this.workOrderRecord);

    publish(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, {
      workOrderJson: this.workOrderJson
    });

    console.log('Published WorkOrder update:', this.workOrderJson);
  }
  /** end */

  handleSelectChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.detail.value;
    this.dispatchFlowEvent(field, this[field]);
    // publish work order update
    const fieldApi = event.target.dataset.api;
    this.workOrderRecord = { ...this.workOrderRecord, [fieldApi]: event.detail.value };
    this.publishWorkOrderUpdate();
  }

  // Show doubt detail field only when doubt point is selected (not empty) and not "ไม่พบ"
  get showDoubtDetail() {
    return this.doubtPoint && this.doubtPoint !== '' && this.doubtPoint !== 'ไม่พบ';
  }

  handleTextChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.detail.value;
    this.dispatchFlowEvent(field, this[field]);
    // publish work order update
    const fieldApi = event.target.dataset.api;
    this.workOrderRecord = { ...this.workOrderRecord, [fieldApi]: event.detail.value };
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
}