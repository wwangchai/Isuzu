/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-23-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class FlowJsonUtil {

    public class Input {
        @InvocableVariable
        public List<SObject> records;
        // @InvocableVariable
        // public SObject singleRecord;
    }

    public class JsonResult {
        @InvocableVariable
        public String json;
    }

    @InvocableMethod(label='Convert SObject List to JSON')
    public static List<JsonResult> toJson(List<Input> request) {
        // if (request[0].singleRecord != null && request[0].records == null) {
        //     request[0].records = new List<SObject>{request[0].singleRecord};
        // }

        List<JsonResult> results = new List<JsonResult>();
        JsonResult jr = new JsonResult();
        jr.json = JSON.serialize(request[0].records);
        results.add(jr);
        return results;
    }
}