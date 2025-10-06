public with sharing class MapComparatorController {

    @AuraEnabled(cacheable=true)
    public static WorkOrder getWorkOrderWithLocations(Id recordId) {
        // Query for the WorkOrder record, including all potential location fields.
        // Using a dynamic query to select all necessary fields.
        String query = 'SELECT Latitude, Longitude, Latitude__c, Longitude__c, ' +
                       'Latitude_3rdN1__c, Longitude_3rdN1__c, ' +
                       'Latitude_3rdN2__c, Longitude_3rdN2__c ' +
                       'FROM WorkOrder WHERE Id = :recordId LIMIT 1';
        
        List<WorkOrder> results = Database.query(query);
        
        if (!results.isEmpty()) {
            return results[0];
        }
        return null;
    }
}