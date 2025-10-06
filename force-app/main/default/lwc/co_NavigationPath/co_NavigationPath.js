import { LightningElement, api } from 'lwc';
import { FlowNavigationNextEvent, FlowNavigationBackEvent } from 'lightning/flowSupport';
import GENERAL_INFORMATION from '@salesforce/label/c.General_Information';
import CAR_USAGE_INFORMATION from '@salesforce/label/c.Car_Usage_Information';

export default class Co_NavigationPath extends LightningElement {
    @api currentStep = 1; // ยังรองรับของเดิม
    @api pageNumber; // เลขหน้าปัจจุบัน (ถ้ามีจะถูกใช้แทน currentStep)
    @api availableActions = []; // รับจาก Flow เพื่อเช็คว่า next ใช้ได้หรือไม่
    @api selectedStep = 0; // ส่งออกให้ Flow ใช้ตัดสินใจหลังจอ (outputOnly)

    // ใช้ค่านี้เป็น current เสมอ
    get currentPage() {
        const num = this.pageNumber != null ? Number(this.pageNumber) : Number(this.currentStep);
        return Number.isNaN(num) ? 1 : num;
    }

    // Custom Labels
    label = {
        generalInformation: GENERAL_INFORMATION,
        carUsageInformation: CAR_USAGE_INFORMATION,
    };

    // กำหนด steps ทั้งหมดพร้อม dynamic properties
    get steps() {
        const stepData = [
            { id: 1, title: this.label.generalInformation },
            { id: 2, title: this.label.carUsageInformation },
            { id: 3, title: 'ข้อมูลที่อยู่' },
            { id: 4, title: 'ข้อมูลอาชีพและรายได้' },
            { id: 5, title: 'ข้อมูลบุคคลที่สาม คนที่ 1' },
            { id: 6, title: 'ข้อมูลบุคคลที่สาม คนที่ 2' },
            { id: 7, title: 'CO Comment' },
            { id: 8, title: 'การแนบเอกสารและภาพถ่าย' }
        ];

        return stepData.map(step => ({
            ...step,
            cssClass: this.getStepCssClass(step.id),
            isSelected: this.isCurrent(step.id),
            isCompleted: this.isCompleted(step.id),
            tabIndex: this.isCurrent(step.id) ? '0' : '-1',
            showIcon: this.isCompleted(step.id) || this.isCurrent(step.id),
            assistiveText: this.getAssistiveText(step.id)
        }));
    }

    // สร้าง CSS class สำหรับแต่ละ step
    getStepCssClass(stepId) {
        let cssClass = 'slds-path__item';
        
        if (this.isCompleted(stepId)) {
            cssClass += ' slds-is-complete';
        } else if (this.isCurrent(stepId)) {
            cssClass += ' slds-is-current slds-is-active';
        } else {
            cssClass += ' slds-is-incomplete';
        }
        
        return cssClass;
    }

    // สร้าง assistive text สำหรับแต่ละ step
    getAssistiveText(stepId) {
        if (this.isCompleted(stepId)) {
            return 'Stage Complete';
        } else if (this.isCurrent(stepId)) {
            return 'Current Stage:';
        } else {
            return 'Stage Incomplete';
        }
    }

    // ตรวจสอบว่า step นั้นเสร็จแล้วหรือไม่
    isCompleted(stepId) {
        return stepId < this.currentPage;
    }

    // ตรวจสอบว่า step นั้นเป็น current หรือไม่
    isCurrent(stepId) {
        return stepId === this.currentPage;
    }

    // ตรวจสอบว่า step นั้นยังไม่เสร็จหรือไม่
    isIncomplete(stepId) {
        return stepId > this.currentPage;
    }

    // คลิกที่ step: บันทึก selectedStep และสั่ง Next ให้ Flow ไป Decision เพื่อกระโดดไปหน้าที่เลือก
    handleStepClick(event) {
        event.preventDefault();
        const targetId = Number(event.currentTarget.dataset.id);
        if (Number.isNaN(targetId) || targetId === this.currentPage) return;

        // อัปเดตขั้นตอนปัจจุบันทันทีเพื่อให้ UI ไฮไลท์ตามที่คลิก
        this.currentStep = targetId;
        this.pageNumber = targetId;

        // ตั้งค่าให้ Flow ตรวจตัดสินใจหลังจอ
        this.selectedStep = targetId;

        // ออกจากจอด้วย Next เพื่อให้ Flow ไป Decision เลือกทาง
        // บาง org availableActions อาจไม่ถูก wire เข้ามาใน design-time mapping
        // จึงส่ง Next แบบไม่พึ่งค่า availableActions เพื่อให้แน่ใจว่ามีการนำทาง
        this.dispatchEvent(new FlowNavigationNextEvent());
    }
}