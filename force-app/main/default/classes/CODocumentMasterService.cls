/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-24-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class CODocumentMasterService {
    // public CODocumentMasterResponseWrapper responseData { get; private set; }

    public class Output {
        @InvocableVariable
        public CODocumentMasterResponseWrapper response;
        @InvocableVariable
        public String rawResponse;
        @InvocableVariable
        public Boolean isNoUpdateFound;
    }

    @InvocableMethod
    public static List<Output> process(List<String> inquiry_date) {
        Output output = new Output();
        output.response = CODocumentMasterService(inquiry_date[0]);
        output.rawResponse = JSON.serialize(output.response);
        output.isNoUpdateFound = output.response.data.category.size() == 0;
        return new List<Output>{output};
    }

    public static CODocumentMasterResponseWrapper CODocumentMasterService(String inquiry_date) {
        CODocumentMasterResponseWrapper responseData;
        // Get access token
       MSSGatewayAccessToken mss_token;
        if (!test.isRunningTest()) {
            mss_token = MSSGatewayAuthService.getAuthToken();
        } else {
            mss_token = new MSSGatewayAccessToken();
            mss_token.data = new MSSGatewayAccessToken.TokenData(); // สร้าง instance ของ inner class
            mss_token.data.access_token = 'fake-token';
        }

        // สร้าง request wrapper object จาก inquiry_date
        CODocumentMasterRequestWrapper requestWrapper = new CODocumentMasterRequestWrapper();
        requestWrapper.inquiry_date = inquiry_date;

        // Prepare HTTP request
        Http http = new Http();
        HttpRequest req = new HttpRequest();

        // Replace this with the actual API endpoint
        // String endpoint = 'https://xgateway.icttil.com/mss-gateway/authen/api/v1';
        External_API_Config__mdt config = [SELECT BaseUrl__c, Http_Method__c From External_API_Config__mdt Where DeveloperName = 'MSS_Document_Master'];

        // req.setEndpoint(endpoint);
        // req.setMethod('POST');
        req.setEndpoint(config.BaseUrl__c);
        req.setMethod(config.Http_Method__c);        
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer ' + mss_token.data.access_token);

        // Set body with serialized request object
        String body = JSON.serialize(requestWrapper);
        req.setBody(body);

        try {
            System.debug('Request Body: ' + body);
            System.debug('Request Endpoint: ' + req.getEndpoint());
            // Send request
            HttpResponse res = http.send(req);

            // Process successful response
            if (res.getStatusCode() == 200) {
                responseData = (CODocumentMasterResponseWrapper) JSON.deserialize(res.getBody(), CODocumentMasterResponseWrapper.class);
                System.debug('Success: ' + res.getBody());
                return responseData;
            } else {
                System.debug('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getBody());
                throw new CalloutException('API call failed: ' + res.getStatus());
            }
        } catch (Exception ex) {
            System.debug('Exception during callout: ' + ex.getMessage());
            throw ex;
        }
    }
}