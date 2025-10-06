public with sharing class CustomerPhotoController {
    @AuraEnabled(cacheable=true)
    public static String getPhotoUrl(Id workOrderId) {
        WorkOrder wo = [SELECT Photo_URL__c FROM WorkOrder WHERE Id = :workOrderId LIMIT 1];
        return wo.Photo_URL__c;
    }
}