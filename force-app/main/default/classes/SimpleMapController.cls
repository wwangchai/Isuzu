public with sharing class SimpleMapController {
    @AuraEnabled public Decimal originalLat { get; private set; }
    @AuraEnabled public Decimal originalLon { get; private set; }
    @AuraEnabled public Decimal comparisonLat { get; private set; }
    @AuraEnabled public Decimal comparisonLon { get; private set; }
    @AuraEnabled public Decimal comparisonLat2 { get; private set; }
    @AuraEnabled public Decimal comparisonLon2 { get; private set; }
    @AuraEnabled public Decimal comparisonLat3 { get; private set; }
    @AuraEnabled public Decimal comparisonLon3 { get; private set; }
    @AuraEnabled public Boolean hasError { get; private set; }
    @AuraEnabled public String errorMessage { get; private set; }

    public SimpleMapController() {
        this.hasError = false;
        
        // รับ parameter ทั้ง 'id' และ 'recordId'
        String recordId = ApexPages.currentPage().getParameters().get('id');
        if (String.isBlank(recordId)) {
            recordId = ApexPages.currentPage().getParameters().get('recordId');
        }
        
        // เช็คว่ามี recordId หรือไม่
        if (String.isBlank(recordId)) {
            this.hasError = true;
            this.errorMessage = 'ไม่พบ Work Order ID: null หรือไม่มีสิทธิ์เข้าถึง';
            return;
        }
        
        try {
            // Query for the specific Work Order record
            WorkOrder wo = [
                SELECT Latitude, Longitude, Latitude__c, Longitude__c,
                       Latitude_3rdN1__c, Longitude_3rdN1__c,
                       Latitude_3rdN2__c, Longitude_3rdN2__c
                FROM WorkOrder 
                WHERE Id = :recordId 
                LIMIT 1
            ];
            
            // Assign values to the properties
            this.originalLat = wo.Latitude;
            this.originalLon = wo.Longitude;
            this.comparisonLat = wo.Latitude__c;
            this.comparisonLon = wo.Longitude__c;
            this.comparisonLat2 = wo.Latitude_3rdN1__c;
            this.comparisonLon2 = wo.Longitude_3rdN1__c;
            this.comparisonLat3 = wo.Latitude_3rdN2__c;
            this.comparisonLon3 = wo.Longitude_3rdN2__c;
            
            // Check if any coordinate is null
            if (this.originalLat == null || this.originalLon == null || 
                this.comparisonLat == null || this.comparisonLon == null) {
                this.hasError = true;
                this.errorMessage = 'ข้อมูลพิกัดใน Record ไม่ครบถ้วน (Original หรือ Page 1)';
            }
            
        } catch (QueryException e) {
            this.hasError = true;
            this.errorMessage = 'ไม่พบ Work Order ID: ' + recordId + ' หรือไม่มีสิทธิ์เข้าถึง';
        } catch (Exception e) {
            this.hasError = true;
            this.errorMessage = 'เกิดข้อผิดพลาด: ' + e.getMessage();
        }
    }
}