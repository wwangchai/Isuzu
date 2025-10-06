/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COUploadDocumentService {
    
    public static COUploadDocumentResponseWrapper uploadDocument(COUploadDocumentRequestWrapper requestBody) {
        External_API_Config__mdt config = [SELECT BaseUrl__c, Http_Method__c From External_API_Config__mdt Where DeveloperName = 'MSS_Upload_Document'];
        try {            

            // Get access token
            MSSGatewayAccessToken mss_token;
            if (!test.isRunningTest()) {
                mss_token = MSSGatewayAuthService.getAuthToken();
            } else {
                mss_token = new MSSGatewayAccessToken();
                mss_token.data = new MSSGatewayAccessToken.TokenData(); // สร้าง instance ของ inner class
                mss_token.data.access_token = 'fake-token';
            }

            // สร้าง Http Request
            HttpRequest req = new HttpRequest();
            // req.setEndpoint('callout:Your_Named_Credential/your-api-endpoint'); // เปลี่ยนตามจริง
            // req.setMethod('POST');
            req.setEndpoint(config.BaseUrl__c); // เปลี่ยนตามจริง
            req.setMethod(config.Http_Method__c);            
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer ' + mss_token.data.access_token);

            // แปลง Request Object -> JSON
            String jsonBody = JSON.serialize(requestBody);
            // jsonBody = jsonBody.replaceAll('null', '""');

            // req.setHeader('Content-Length', String.valueOf(jsonBody.length()));

            /** for dry test only [20/08/2025] */
            // StaticResource sr = [SELECT Body FROM StaticResource WHERE Name = 'MSS_Mock_Upload_Document'];
            // String jsonBody = sr.Body.toString();
            System.debug(jsonBody);
            req.setBody(jsonBody);

            // เรียก API
            Http http = new Http();
            HTTPResponse res = http.send(req);

            // remove file data for logging
            requestBody.files.file_data = '<removed-for-logging>'; 
            // ตรวจสอบสถานะการตอบกลับ
            if (res.getStatusCode() == 200) {
                System.debug(res.getBody());
                IntegrationErrorLogger.log('Outbound', config.BaseUrl__c, JSON.serialize(requestBody), res.getBody(), res.getStatusCode() + '', null, null, 'Upload Document', true);
                return (COUploadDocumentResponseWrapper) JSON.deserialize(res.getBody(), COUploadDocumentResponseWrapper.class);
            } else {
                COUploadDocumentResponseWrapper errorRes = new COUploadDocumentResponseWrapper();
                errorRes.status_code = String.valueOf(res.getStatusCode());
                errorRes.message_status = 'Error: ' + res.getStatus();
                IntegrationErrorLogger.log('Outbound', config.BaseUrl__c, JSON.serialize(requestBody), res.getBody(), res.getStatusCode() + '', null, null, 'Upload Document', false);
                return errorRes;
            }
        } catch (Exception e) {
            COUploadDocumentResponseWrapper exRes = new COUploadDocumentResponseWrapper();
            exRes.status_code = '500';
            exRes.message_status = 'Exception: ' + e.getMessage();
            // insert log
            requestBody.files.file_data = '<removed-for-logging>'; // remove file data for logging
            IntegrationErrorLogger.log('Outbound', config.BaseUrl__c, JSON.serialize(requestBody), e.getMessage(), '500', null, null, 'Upload Document', false);
            return exRes;
        }
    }
}