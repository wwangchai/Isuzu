/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-26-2025
 * @last modified by  : wara.wangchai
**/
trigger WorkOrderTrigger on WorkOrder (before update) {
    
    if (Trigger.isBefore && Trigger.isUpdate) {
        WorkOrderTriggerHandler.storeTempUserSessionId(Trigger.new);
        WorkOrderTriggerHandler.validateBeforeCompletion(Trigger.new, Trigger.oldMap);        
    }

}