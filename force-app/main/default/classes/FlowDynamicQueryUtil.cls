/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-30-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class FlowDynamicQueryUtil {

    public class Output {
        @InvocableVariable
        public List<SObject> result;
    }

    @InvocableMethod(label='Dynamic Query in Flow')
    public static List<Output> query(List<String> queryStr) {
        List<Output> results = new List<Output>();
        Output output = new Output();
        output.result = Database.query(queryStr[0]);
        results.add(output);
        return results;
    }

}