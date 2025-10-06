/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-28-2025
 * @last modified by  : wara.wangchai
**/
@isTest
public with sharing class COWOGetPicklistLabelTest {

    public static testMethod void testCOWOGetPicklistLabel() {
        Address_Lookup__c al = new Address_Lookup__c(
            Name = 'Test',
            District__c = 'Test District',
            Sub_District__c = 'Test Sub District',
            Province__c = 'Test Province',
            Postal_Code__c = '12345',
            TAMBON_CODE__c = '01967',
            AMPHUR_CODE__c = '00189',
            STATE_CODE__c = '00123'
        );
        insert al;
        Territory_Address_Lookup__c tal = new Territory_Address_Lookup__c(
            Sub_District_ID__c = '530101',
            Sub_District__c = 'Test Sub District',
            District__c = 'Test District',
            Province__c = 'Test Province',
            Postal_Code__c = '12345'
        );
        insert tal;
        WorkOrder wo = new WorkOrder(
            Applicant_Type__c = 'Borrower',
            AMLO_Reason__c = '00017',
            Address_Lookup__c = al.Id,
            Province__c = al.Province__c,
            District__c = al.District__c,
            Sub_District__c = al.Sub_District__c
        );
        insert wo;
        WOPicklistLabelWrapper woPicklistLabel = COWOGetPicklistLabel.getLabel(new List<String>{wo.Id})[0].woPicklistLabel;
        System.debug(JSON.serializePretty(woPicklistLabel));
    }

}