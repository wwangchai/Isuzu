/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-28-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COScreenFlowButtonController {

    @AuraEnabled
    public static void saveDraft(String workOrderJson) {
        if (String.isBlank(workOrderJson)) {
            throw new AuraHandledException('WorkOrder JSON is required.');
        }
        WorkOrder wo = (WorkOrder) JSON.deserialize(workOrderJson, WorkOrder.class);
        if (wo.Id == null) {
            throw new AuraHandledException('WorkOrder Id is required for update.');
        }        
        System.debug('WorkOrder saved: ' + wo);
        update wo;
    }

}