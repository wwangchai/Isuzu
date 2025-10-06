/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-28-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class PicklistUtil {
    
    /**
     * Get the picklist label by its value
     *
     * @param sObjectTypeName The API name of the object (e.g. 'WorkOrder')
     * @param fieldName The API name of the picklist field (e.g. 'AMLO_Reason__c')
     * @param value The stored API value (e.g. '00001')
     * @return The picklist label (e.g. 'Reason 1') or the value if not found
     */
    public static String getPicklistLabel(String sObjectTypeName, String fieldName, String value) {
        if (String.isEmpty(value)) return '';

        Schema.SObjectType sobjectType = Schema.getGlobalDescribe().get(sObjectTypeName);
        if (sobjectType == null) return value;

        Schema.DescribeSObjectResult objDescribe = sobjectType.getDescribe();
        Schema.DescribeFieldResult fieldDescribe = objDescribe.fields.getMap().get(fieldName).getDescribe();

        for (Schema.PicklistEntry ple : fieldDescribe.getPicklistValues()) {
            if (ple.getValue() == value) {
                return ple.getLabel();
            }
        }
        return value; // fallback
    }
}