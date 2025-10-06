/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COUploadDocumentContoller {

    @AuraEnabled
    public static List<ContentVersion> getContentVersionFromId(List<String> contentVerionIds) {
        return [SELECT Id, Title, PathOnClient, ContentDocumentId, ContentSize, IsSynced__c, IsSyncedError__c, Synced_Error_Message__c, Category_Code__c, Document_Name__c, Document_Code__c, 
        Document_Id__c, VersionData, File_Data__c FROM ContentVersion WHERE Id IN :contentVerionIds AND IsLatest = true AND File_Link__c = null order by Document_Code__c];
    }

    @AuraEnabled
    public static String getContentVersionDataAsBase64(String contentVersionId) {
        ContentVersion cv = [SELECT VersionData FROM ContentVersion WHERE Id = :contentVersionId LIMIT 1];
        if (cv.VersionData != null) {
            return EncodingUtil.base64Encode(cv.VersionData);
        }
        return null;
    } 

    @AuraEnabled
    public static String uploadDocument(String workOrderId, String contentVersionId, String categoryCode, String documentCode, String documentId, String fileName, String fileType, String fileData, Boolean isCreate) {
        COUploadDocumentResponseWrapper response;
        Integration_Log__c log;
        try {
            COUploadDocumentRequestWrapper wrapper = new COUploadDocumentRequestWrapper();
            WorkOrder wo = [SELECT Id, CaseId, Case.CAP_Application_No__c, Case.D_Easy_Application_Number__c, Applicant_Type__c, AccountId, Account.FirstName, 
            Account.LastName, Account.Name, Account.RecordType.DeveloperName, Account.ID_Card_Number__c, Account.Customer_Ref__c From WorkOrder Where Id = :workOrderId LIMIT 1];            
            // Applicant__c applicant = [SELECT Id From Applicant__c Where Account__c = :wo.AccountId AND Application__c = :wo.CaseId];  
            // wrapper.mss_application_ref = wo.Case.CAP_Application_No__c != null? wo.Case.CAP_Application_No__c : wo.Case.D_Easy_Application_Number__c;            
            wrapper.application_source = wo.Case.CAP_Application_No__c != null? 'CAP' : 'MSS';
            wrapper.application_ref = wo.Case.CAP_Application_No__c != null? wo.Case.CAP_Application_No__c : wo.Case.D_Easy_Application_Number__c;
            wrapper.applicant_type = wo.Applicant_Type__c;
            wrapper.applicant_ref = wo.Account.Customer_Ref__c;
            wrapper.mss_applicant_ref = wo.AccountId;    
            wrapper.id_no = AesEncryptionUtil.encrypt(wo.Account.ID_Card_Number__c);      
            wrapper.guarantor_no = wo.Applicant_Type__c == 'Borrower'? null : '1';
            wrapper.applicant_name = AesEncryptionUtil.encrypt(wo.Account.FirstName == null? wo.Account.Name : wo.Account.FirstName);
            wrapper.applicant_middle_name = null;
            wrapper.applicant_last_name = AesEncryptionUtil.encrypt(wo.Account.LastName);
            wrapper.name_of_user = AesEncryptionUtil.encrypt(UserInfo.getFirstName());
            wrapper.last_name_of_user = AesEncryptionUtil.encrypt(UserInfo.getLastName());
            wrapper.user_email = AesEncryptionUtil.encrypt(UserInfo.getUserEmail());
            User u = [SELECT UserRole.Name, Branch__c From User Where Id = :UserInfo.getUserId()];
            wrapper.role = u.UserRole.Name;
            // wrapper.branch = u.Branch__c;
            wrapper.region = u.Branch__c;
            wrapper.from_system = 'MSS';
            // find associate and sub category to get prefix for renaming file name
            String associateCatePrefix = '';
            String subCategoryPrefix = '';
            for (Map_Associate_With_Master_Category_Doc__c mapAssoCate : [SELECT Prefix__c From Map_Associate_With_Master_Category_Doc__c Where Category_Code__r.Category_Code__c = :categoryCode limit 1]) {
                associateCatePrefix = mapAssoCate.Prefix__c;
            }
            for (Master_Sub_Category_Doc__c subCate : [SELECT Prefix__c From Master_Sub_Category_Doc__c Where Subcategory_Doc_Code__c = :documentCode limit 1]) {
                subCategoryPrefix = subCate.Prefix__c;
            }
            // prepare file content for uploading
            COUploadDocumentRequestWrapper.FilesWrapper fileWrapper = new COUploadDocumentRequestWrapper.FilesWrapper();
            // String documentId = wo.Id + '-' + documentCode;
            fileWrapper.file_name = associateCatePrefix + subCategoryPrefix + fileName;
            fileWrapper.file_type = fileType;
            fileWrapper.category_code = categoryCode;
            fileWrapper.document_code = documentCode;
            fileWrapper.document_id = documentId;
            fileWrapper.file_data = fileData;
            fileWrapper.action = isCreate? 'create' : 'delete';
            wrapper.files = fileWrapper;
            // Call Apex API Callout Class
            response = COUploadDocumentService.uploadDocument(wrapper);
            // log = new Integration_Log__c();
            // log.Direction__c = 'Outbound';
            // log.Endpoint_URL__c = [SELECT BaseUrl__c From External_API_Config__mdt Where DeveloperName = 'MSS_Upload_Document' limit 1].BaseUrl__c;
            // fileWrapper.file_data = '<removed-for-logging>'; // remove for logging
            // log.Request_Body__c = JSON.serialize(wrapper);
            // log.Response_Body__c = JSON.serialize(response);
            // log.Related_Record_Id__c = contentVersionId;
            // log.Related_Object__c = 'ContentVersion';
            // log.Integration_Log_Type__c = 'Upload Document';
            if (response.status_code == '200') {
                // insert work order document
                Work_Order_Document__c woDocument = new Work_Order_Document__c();
                woDocument.Application_Link__c = response.application_link;
                woDocument.File_Link__c = response.file_link;
                woDocument.Work_Order__c = workOrderId;
                woDocument.File_Name__c = fileWrapper.file_name;
                woDocument.File_Type__c = fileType;
                woDocument.Category_Code__c = categoryCode;
                woDocument.Document_Code__c = documentCode;
                woDocument.Document_Id__c = documentId;
                upsert woDocument Document_Id__c;
                // also update content version
                ContentVersion cv = new ContentVersion(
                    Id = contentVersionId,
                    Application_Link__c = response.application_link,
                    File_Link__c = response.file_link
                );
                update cv;
                // create a success integration log
                log.Success__c = true;
                // Database.insert(log, false); 
                return null;
            } else {
                // create a fail integration log
                // log.Success__c = false;
                // Database.insert(log, false); 
                // saveLogAsync(log.Direction__c, log.Endpoint_URL__c, log.Request_Body__c, log.Response_Body__c, log.Related_Record_Id__c, log.Related_Object__c, log.Integration_Log_Type__c, false);
                throw new AuraHandledException(response.message_status);
            }
        } catch (Exception e) {                        
            if (response != null) {
                throw new AuraHandledException(response.message_status);
            } else {
                throw new AuraHandledException(e.getMessage());
            }
        } finally {
            // saveLogAsync(log.Direction__c, log.Endpoint_URL__c, log.Request_Body__c, log.Response_Body__c, log.Related_Record_Id__c, log.Related_Object__c, log.Integration_Log_Type__c, false);
        }
    }

    // @future
    // public static void saveLogAsync(String direction, String endpointUrl, String requestBody, String responseBody, String relatedRecordId, String relatedObject, String integrationLogType, Boolean success, String statusCode) {
    //     Integration_Log__c log = new Integration_Log__c();
    //     log.Direction__c = direction;
    //     log.Endpoint_URL__c = endpointUrl;
    //     log.Request_Body__c = requestBody;
    //     log.Response_Body__c = responseBody;
    //     log.Related_Record_Id__c = relatedRecordId;
    //     log.Related_Object__c = relatedObject;
    //     log.Integration_Log_Type__c = integrationLogType;
    //     log.Success__c = success;
    //     log.Status_Code__c = statusCode;
    //     // Database.insert(log, false);
    //     insert log;
    // }
}