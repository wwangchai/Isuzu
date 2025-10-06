/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-29-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COWOUpdateLatLong {

    // @AuraEnabled
    @RemoteAction
    public static void updateLatLong(Integer pageNum, String woId, Double lat, Double lng, String reason, Double distance) {
        try {
            // Validate parameters
            if (String.isBlank(woId)) {
                throw new AuraHandledException('Work Order ID is required');
            }
            
            if (pageNum == null || pageNum < 1) {
                throw new AuraHandledException('Invalid page number: ' + pageNum);
            }
            
            if (lat == null || lng == null) {
                throw new AuraHandledException('Latitude and Longitude are required');
            }
            
            if (distance == null || distance < 0) {
                throw new AuraHandledException('Distance is required and must be non-negative');
            }
            
            System.debug('Updating WorkOrder: ' + woId + ' with pageNum: ' + pageNum + ', lat: ' + lat + ', lng: ' + lng);
            System.debug('Parameters received: pageNum=' + pageNum + ', woId=' + woId + ', lat=' + lat + ', lng=' + lng + ', reason=' + reason + ', distance=' + distance);
            
            // Check CRUD permissions
            if (!Schema.sObjectType.WorkOrder.isUpdateable()) {
                throw new AuraHandledException('Insufficient permission to update Work Orders');
            }
            
            // Check field-level security for latitude/longitude fields
            Map<String, Schema.SObjectField> fieldMap = Schema.sObjectType.WorkOrder.fields.getMap();
            List<String> fieldsToCheck = new List<String>();
            
            if (pageNum == 3) {
                fieldsToCheck.addAll(new List<String>{'Latitude__c', 'Longitude__c', 'PinOver500MAddress__c', 'Over500MReasonAddress__c', 'Distance_Over_500_Address__c'});
            } else if (pageNum == 5) {
                fieldsToCheck.addAll(new List<String>{'Latitude_3rdN1__c', 'Longitude_3rdN1__c', 'PinOver500MPerson1__c', 'Over500MReasonPerson1__c', 'Distance_Over_500_Person1__c'});
            } else if (pageNum == 6) {
                fieldsToCheck.addAll(new List<String>{'Latitude_3rdN2__c', 'Longitude_3rdN2__c', 'PinOver500MPerson2__c', 'Over500MReasonPerson2__c', 'Distance_Over_500_Person2__c'});
            }
            
            System.debug('Fields to check: ' + fieldsToCheck);
            for (String fieldName : fieldsToCheck) {
                System.debug('Checking field: ' + fieldName);
                if (!fieldMap.containsKey(fieldName)) {
                    System.debug('Field does not exist: ' + fieldName);
                    throw new AuraHandledException('Field does not exist: ' + fieldName);
                }
                if (!fieldMap.get(fieldName).getDescribe().isUpdateable()) {
                    System.debug('Insufficient permission to update field: ' + fieldName);
                    throw new AuraHandledException('Insufficient permission to update field: ' + fieldName);
                }
                System.debug('Field ' + fieldName + ' is valid and updateable');
            }
            
            // Verify WorkOrder exists first
            System.debug('Looking for WorkOrder with WorkOrderNumber: ' + woId);
            // List<WorkOrder> existingWO = [SELECT Id FROM WorkOrder WHERE Id = :woId LIMIT 1];
            List<WorkOrder> existingWO = [SELECT Id FROM WorkOrder WHERE WorkOrderNumber = :woId LIMIT 1];
            if (existingWO.isEmpty()) {
                System.debug('WorkOrder not found with WorkOrderNumber: ' + woId);
                throw new AuraHandledException('WorkOrder not found: ' + woId);
            }
            System.debug('Found WorkOrder with Id: ' + existingWO[0].Id);
            
            // WorkOrder wo = new WorkOrder(Id = woId);
            WorkOrder wo = new WorkOrder(Id = existingWO[0].Id);
            
            // Update based on page number
            if (pageNum == 3) {
                wo.Latitude__c = lat;
                wo.Longitude__c = lng;
                wo.PinOver500MAddress__c = !String.isBlank(reason) ? 'Yes' : 'No';
                wo.Over500MReasonAddress__c = reason;
                wo.Distance_Over_500_Address__c = distance;
            } else if (pageNum == 5) {
                wo.Latitude_3rdN1__c = lat;
                wo.Longitude_3rdN1__c = lng;
                wo.PinOver500MPerson1__c = !String.isBlank(reason) ? 'Yes' : 'No';
                wo.Over500MReasonPerson1__c = reason;
                wo.Distance_Over_500_Person1__c = distance;
            } else if (pageNum == 6) {
                wo.Latitude_3rdN2__c = lat;
                wo.Longitude_3rdN2__c = lng;
                wo.PinOver500MPerson2__c = !String.isBlank(reason) ? 'Yes' : 'No';
                wo.Over500MReasonPerson2__c = reason;
                wo.Distance_Over_500_Person2__c = distance;
            } else {
                throw new AuraHandledException('Unsupported page number: ' + pageNum + '. Supported values are 3, 5, or 6.');
            }
            
            System.debug('About to update WorkOrder with data: ' + JSON.serialize(wo));
            update wo;
            
            System.debug('WorkOrder updated successfully');
            
        } catch (Exception e) {
            System.debug('Error in updateLatLong: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            throw new AuraHandledException('Error updating location: ' + e.getMessage());
        }
    }

}