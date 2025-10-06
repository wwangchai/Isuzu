/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-30-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, track, api } from 'lwc';
import APPLICATION_NUMBER from '@salesforce/label/c.Application_Number';
import APPLICATION_TYPE from '@salesforce/label/c.Application_Type';

export default class Co_OccupationIncome extends LightningElement {
  @api occupationJson;  // Flow passes this
  occupationList = [];

  connectedCallback() {
    if (this.occupationJson) {
      this.occupationList = JSON.parse(this.occupationJson);
    }
  }

  // Header/basic (Flow inputs)
  // @api applicationNo = '';
  @api applicationNo;
  @api applicantType = '';

  // Labels
  label = {
    applicationNumber: APPLICATION_NUMBER,
    applicationType: APPLICATION_TYPE
  };

  // Getter for template compatibility
  get applicationNumber() {
    return this.applicationNo;
  }

  // Career group (Flow input)
  @api careerGroup = '';
  careerGroupOptions = [
    { label: 'UE', value: 'UE' },
    { label: 'RE', value: 'RE' }
  ];

  // Additional occupation fields (Flow inputs)
  @api companyName = '';
  @api jobDescription = '';
  @api position = '';
  @api industry = '';
  @api businessProduct = '';

  // Occupation type radio
  // @api occupationType = 'main';
  @api occupationType = '01';
  occupationTypeOptions = [
    { label: 'อาชีพหลัก', value: '01' },
    { label: 'อาชีพเสริม', value: '02' }
  ];

  // Income and costs
  @api incomeGrossMonthly = 0; // before cost
  @api costMaterial = 0;
  @api costLabor = 0;
  @api costRent = 0;
  @api costOther = 0;
  @api costOtherText = '';

  // Debts
  @api hasDebtHouse = false;
  @api debtHouseAmount = 0;
  @api hasDebtCar = false;
  @api debtCarAmount = 0;
  @api hasDebtCreditCard = false;
  @api debtCreditCardAmount = 0;
  @api hasDebtPersonalLoan = false;
  @api debtPersonalLoanAmount = 0;
  @api hasDebtMotorcycle = false;
  @api debtMotorcycleAmount = 0;
  @api hasDebtOther = false;
  @api debtOtherText = '';
  @api debtOtherAmount = 0;

  // Personal expenses
  @api expenseRentHouse = 0;
  @api expenseParking = 0;
  @api expenseOtherText = '';
  @api expenseOtherAmount = 0;
  @api expectedQuantity = 0;
  @api extraDetails = '';

  // Helpers to coerce Flow input types
  toNumber(value) {
    const n = parseFloat(value);
    return Number.isNaN(n) ? 0 : n;
  }

  asBool(value) {
    if (typeof value === 'string') {
      const v = value.trim().toLowerCase();
      return v === 'true' || v === '1' || v === 'yes' || v === 'y';
    }
    return !!value;
  }

  // Computed disables
  get disableDebtHouseAmount() { return !this.asBool(this.hasDebtHouse); }
  get disableDebtCarAmount() { return !this.asBool(this.hasDebtCar); }
  get disableDebtCreditCardAmount() { return !this.asBool(this.hasDebtCreditCard); }
  get disableDebtPersonalLoanAmount() { return !this.asBool(this.hasDebtPersonalLoan); }
  get disableDebtMotorcycleAmount() { return !this.asBool(this.hasDebtMotorcycle); }
  get disableDebtOtherText() { return !this.asBool(this.hasDebtOther); }
  get disableDebtOtherAmount() { return !this.asBool(this.hasDebtOther); }

  // Totals
  get totalCost() {
    return this.toNumber(this.costMaterial) + this.toNumber(this.costLabor) + this.toNumber(this.costRent) + this.toNumber(this.costOther);
  }

  get netIncomeMonthly() {
    const net = this.toNumber(this.incomeGrossMonthly) - this.totalCost;
    return net >= 0 ? net : 0;
  }

  get totalDebt() {
    return (
      (this.asBool(this.hasDebtHouse) ? this.toNumber(this.debtHouseAmount) : 0) +
      (this.asBool(this.hasDebtCar) ? this.toNumber(this.debtCarAmount) : 0) +
      (this.asBool(this.hasDebtCreditCard) ? this.toNumber(this.debtCreditCardAmount) : 0) +
      (this.asBool(this.hasDebtPersonalLoan) ? this.toNumber(this.debtPersonalLoanAmount) : 0) +
      (this.asBool(this.hasDebtMotorcycle) ? this.toNumber(this.debtMotorcycleAmount) : 0) +
      (this.asBool(this.hasDebtOther) ? this.toNumber(this.debtOtherAmount) : 0)
    );
  }

  get totalPersonalExpense() {
    return this.toNumber(this.expenseRentHouse) + this.toNumber(this.expenseParking) + this.toNumber(this.expenseOtherAmount);
  }

  get totalDebtAndExpense() {
    return this.totalDebt + this.totalPersonalExpense;
  }

  get remainingIncome() {
    const remain = this.netIncomeMonthly - this.totalDebtAndExpense;
    return remain >= 0 ? remain : 0;
  }

  // Handlers
  handleNumberChange(event) {
    const field = event.target.dataset.id;
    const value = parseFloat(event.detail.value);
    const numericValue = isNaN(value) ? 0 : value;
    this[field] = numericValue;
  }

  handleTextChange(event) {
    const field = event.target.dataset.id;
    this[field] = event.detail.value || '';
  }

  handleCheckboxChange(event) {
    const field = event.target.dataset.id;
    const checked = event.detail.checked;
    this[field] = checked;

    // If turned off, zero-out corresponding amount/text
    switch (field) {
      case 'hasDebtHouse':
        if (!checked) this.debtHouseAmount = 0;
        break;
      case 'hasDebtCar':
        if (!checked) this.debtCarAmount = 0;
        break;
      case 'hasDebtCreditCard':
        if (!checked) this.debtCreditCardAmount = 0;
        break;
      case 'hasDebtPersonalLoan':
        if (!checked) this.debtPersonalLoanAmount = 0;
        break;
      case 'hasDebtMotorcycle':
        if (!checked) this.debtMotorcycleAmount = 0;
        break;
      case 'hasDebtOther':
        if (!checked) {
          this.debtOtherText = '';
          this.debtOtherAmount = 0;
        }
        break;
      default:
        break;
    }
  }
}