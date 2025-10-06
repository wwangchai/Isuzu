/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class IntegrationErrorLogger {

    // @future
    public static void log(String direction, String endpointUrl, String requestBody, String responseBody, String statusCode, String relatedRecordId, String relatedObject, String integrationLogType, Boolean success) {
        // create integration log
        try {
            Integration_Log_Event__e logEvent = new Integration_Log_Event__e();
            logEvent.Direction__c = direction;
            logEvent.Endpoint_URL__c = endpointUrl;
            logEvent.Request_Body__c = requestBody;
            logEvent.Response_Body__c = responseBody;
            logEvent.Status_Code__c = statusCode;
            logEvent.Integration_Log_Type__c = integrationLogType;
            logEvent.Correlation_Id__c = String.valueOf(Crypto.getRandomLong());
            System.debug(logEvent);
            Database.SaveResult sr = EventBus.publish(logEvent);
            if (!sr.isSuccess()) {
                System.debug('ErrorLogger: failed to publish event: ' + sr.getErrors()[0].getMessage());
            }            
            // Integration_Log__c log = new Integration_Log__c();
            // log.Direction__c = direction;
            // log.Endpoint_URL__c = endpointUrl;
            // log.Request_Body__c = requestBody;
            // log.Response_Body__c = responseBody;
            // log.Status_Code__c = statusCode;
            // log.Success__c = success;
            // log.Integration_Log_Type__c = integrationLogType;
            // log.Related_Record_Id__c = relatedRecordId;
            // log.Related_Object__c = relatedObject;            
            // insert log;
        } catch (Exception e) {
            System.debug('ErrorLogger: unexpected failure ' + e.getMessage());
        }
    }

}