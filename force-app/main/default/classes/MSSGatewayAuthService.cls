/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : wara.wangchai
**/
public class MSSGatewayAuthService {

    private static String TEMP_USER_SESSION_ID;

    public static MSSGatewayAccessToken getAuthToken(String tempUserSessionId) {
        if (tempUserSessionId != null) {
            TEMP_USER_SESSION_ID = tempUserSessionId;
        }
        return getAuthToken();
    }

    public static MSSGatewayAccessToken getAuthToken() {
        // String url = 'https://mssdev_apigw.icttil.com/til-authentication-rest-api/api/v1/Auth/token';
        
        External_API_Config__mdt config = [SELECT BaseUrl__c, Client_ID__c, Client_Secret__c, Grant_Type__c, Http_Method__c From External_API_Config__mdt Where DeveloperName = 'MSS_Gateway_Authentication'];

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        // request.setEndpoint(url);
        // request.setEndpoint('callout:MSS_Gateway_Authentication');
        request.setEndpoint(config.BaseUrl__c);
        request.setMethod(config.Http_Method__c);
        request.setHeader('Content-Type', 'application/json');
        request.setTimeout(20000);
        // สร้าง JSON body
        Map<String, Object> jsonBody = new Map<String, Object>{
                'grant_type' => config.Grant_Type__c,
                'client_id' => config.Client_ID__c,
                'client_secret' => config.Client_Secret__c,
                'user_id'       => UserInfo.getUserId(),
                'session_id'    => UserInfo.getSessionId() == null? TEMP_USER_SESSION_ID : UserInfo.getSessionId(),
                'email'         => UserInfo.getUserEmail(),
                'name'          => UserInfo.getName(),
                'system_id' => 'MSS'
                };
                    
        String body = JSON.serialize(jsonBody);
        system.debug(body);
        request.setBody(body);
        try {
            HttpResponse response = http.send(request);

            // create integration log
            // Integration_Log__c log = new Integration_Log__c();
            // log.Direction__c = 'Outbound';
            // log.Endpoint_URL__c = config.BaseUrl__c;
            // log.Request_Body__c = body;
            // log.Response_Body__c = response.getBody();
            // log.Status_Code__c = response.getStatusCode() + '';
            // log.Success__c = response.getStatusCode() == 200;
            // log.Integration_Log_Type__c = '';
            // insert log;

            if (response.getStatusCode() == 200) {
                return (MSSGatewayAccessToken) JSON.deserialize(response.getBody(), MSSGatewayAccessToken.class);
            } else {
                System.debug('Error Response: ' + response.getBody());
                throw new CalloutException('Status Code: ' + response.getStatusCode() + ', Response: ' + response.getBody());
            }
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            throw e;
        }
    }
}