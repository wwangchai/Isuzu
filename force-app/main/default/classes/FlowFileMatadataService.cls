/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : wara.wangchai
**/
public without sharing class FlowFileMatadataService {

    @AuraEnabled
    public static void updateFileMetadata(Id contentDocumentId, String documentCode, String categoryCode, String documentName, String documentId) {
        ContentVersion cv = [SELECT Id, Document_Name__c, Document_Code__c, Document_Id__c, Category_Code__c FROM ContentVersion WHERE ContentDocumentId = :contentDocumentId AND IsLatest = true LIMIT 1];
        cv.Document_Code__c = documentCode;
        cv.Document_Name__c = documentName;
        cv.Document_Id__c = cv.Id;
        cv.Category_Code__c = categoryCode;
        // Blob fileBody = cv.VersionData;
        // if (fileBody != null) {
        //     cv.File_Data__c = EncodingUtil.base64Encode(cv.VersionData);
        // }
        update cv;
    }   

    @AuraEnabled
    public static void deleteFile(Id contentVersionId) {
        try {
            ContentVersion cv = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
            delete [SELECT Id FROM ContentDocument WHERE Id = :cv.ContentDocumentId LIMIT 1];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

}