/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 10-01-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class WorkOrderValidationService {

    public class SaveResultWrapper {
        @InvocableVariable public Boolean success;
        @InvocableVariable public List<String> messages;
    }

    @InvocableMethod
    public static List<SaveResultWrapper> saveWorkOrder(List<WorkOrder> wo) {
        SaveResultWrapper result = new SaveResultWrapper();
        result.messages = new List<String>();
        try {
            update wo[0]; // trigger fires with addError
            result.success = true;
        } catch (DmlException e) {
            result.success = false;
            // for (Integer i = 0; i < e.getNumDml(); i++) {
            //     // result.messages.add(e.getDmlMessage(i));
            //     // Each getDmlMessage(i) may contain multiple newline-delimited errors
            //     String msg = e.getDmlMessage(i);
            //     if (msg != null) {
            //         // Split into individual lines
            //         for (String line : msg.split('\n')) {
            //             result.messages.add(line.trim());
            //         }
            //     }                
            // }
            if (WorkOrderTriggerHandler.errorCollection != null && WorkOrderTriggerHandler.errorCollection.size() > 0) {
                result.messages.addAll(WorkOrderTriggerHandler.errorCollection);
            }
        }
        return new List<SaveResultWrapper>{result};
    }    

}