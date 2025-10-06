public with sharing class MssApiPocController {
    // --- Base URLs & Credentials ---
    private static final String AUTH_BASE_URL   = 'https://xgateway.icttil.com/mss-gateway/authen/api/v1';
    private static final String XDEASY_BASE_URL = 'https://xgateway.icttil.com/mss-gateway/x-deasy/api/v1/XDeasy';
    private static final String GRANT_TYPE      = 'client_credentials';
    private static final String CLIENT_ID       = '7B1wt9n0WT3PdPXbz6DhIAUzS1UimyOkSVkfssiP32YvUk8c1LYuxQraV7eOqPygCir0f4M6gaWDl7mjAQbeew52kZES159sKuklGwjyfGiSHRbOegxfGojMmTKoB1fj';
    private static final String CLIENT_SECRET   = '4b003d2d-9214-4293-9249-24f4a1612dc1';
    private static final String SYSTEM_ID       = 'MSS';

    // --- Data Models (lowerCamelCase) ---
    public class TokenData {
        @AuraEnabled public String  accessToken   { get; set; }
        @AuraEnabled public String  tokenType     { get; set; }
        @AuraEnabled public Integer expiresIn     { get; set; }
        @AuraEnabled public String  refreshToken  { get; set; }
    }

    public class TokenResponse {
        @AuraEnabled public Integer   status  { get; set; }
        @AuraEnabled public String    message { get; set; }
        @AuraEnabled public TokenData data    { get; set; }
    }

    public class XDeasyLinkData {
        @AuraEnabled public String xdeasyLink { get; set; }
    }

    public class XDeasyLinkResponse {
        @AuraEnabled public Integer        status  { get; set; }
        @AuraEnabled public String         message { get; set; }
        @AuraEnabled public Boolean        result  { get; set; }
        @AuraEnabled public XDeasyLinkData data    { get; set; }
    }

    public class XDeasyGetData {
        @AuraEnabled public String  firstName         { get; set; }
        @AuraEnabled public String  lastName          { get; set; }
        @AuraEnabled public Decimal loanAmount        { get; set; }
        @AuraEnabled public String  userEmail         { get; set; }
        @AuraEnabled public String  mssApplicationNo  { get; set; }
    }

    public class XDeasyGetDataResponse {
        @AuraEnabled public Integer         status  { get; set; }
        @AuraEnabled public String          message { get; set; }
        @AuraEnabled public Boolean         result  { get; set; }
        @AuraEnabled public XDeasyGetData   data    { get; set; }
    }

    // --- 1. Get Access Token ---
    @AuraEnabled(cacheable=false)
     public static TokenResponse getAccessToken() {
        Map<String, Object> body = new Map<String, Object>{
            'grant_type'    => GRANT_TYPE,
            'client_id'     => CLIENT_ID,
            'client_secret' => CLIENT_SECRET,
            'user_id'       => UserInfo.getUserId(),
            'session_id'    => UserInfo.getSessionId(),
            'email'         => UserInfo.getUserEmail(),
            'name'          => UserInfo.getName(),
            'system_id'     => SYSTEM_ID
        };
        HttpRequest req = buildJsonRequest(AUTH_BASE_URL + '/auth/token', body);
        return sendAuthRequest(req);
    }

    // --- 2. Refresh Token ---
    @AuraEnabled(cacheable=false)
    public static TokenResponse refreshAccessToken(String accessToken, String refreshToken) {
        Map<String, Object> body = new Map<String, Object>{
            'access_token'  => accessToken,
            'refresh_token' => refreshToken
        };
        HttpRequest req = buildJsonRequest(AUTH_BASE_URL + '/auth/refresh_token', body);
        return sendAuthRequest(req);
    }


    @AuraEnabled(cacheable=false)
    public static XDeasyLinkResponse getXDeasyLink() {

        TokenResponse tr = getAccessToken();
        String bearer = 'Bearer ' + tr.data.accessToken;


        Map<String, Object> body = new Map<String,Object>{
            'mss_application_no' => 'POC_MSS_API_2025-05-23',
            'first_name'         => UserInfo.getFirstName(),
            'last_name'          => UserInfo.getLastName(),
            'user_email'         => UserInfo.getUserEmail()
        };


        HttpRequest req = buildJsonRequest(XDEASY_BASE_URL + '/getlink', body);
        req.setHeader('Authorization', bearer);

        HTTPResponse res = new Http().send(req);
        if (res.getStatusCode() == 200) {

            String jsonBody = res.getBody();
            Map<String,Object> rootMap = (Map<String,Object>) JSON.deserializeUntyped(jsonBody);
            Map<String,Object> dataMap = (Map<String,Object>) rootMap.get('data');

            XDeasyLinkData xdata = new XDeasyLinkData();
            xdata.xdeasyLink = (String) dataMap.get('xdeasy_link'); 
            XDeasyLinkResponse out = new XDeasyLinkResponse();
            out.status  = ((Decimal) rootMap.get('status')).intValue();
            out.message = (String)  rootMap.get('message');
            out.result  = (Boolean) rootMap.get('result');
            out.data    = xdata;
            return out;
        }
        throw new CalloutException('XDeasy getlink failed. Status=' + res.getStatusCode() + ' Body=' + res.getBody());
    }


    // --- 4. Get X-Deasy Data ---
    @AuraEnabled(cacheable=false)
    public static XDeasyGetDataResponse getXDeasyData(String mssApplicationNo) {
        TokenResponse tr = getAccessToken();
        String bearer = 'Bearer ' + tr.data.accessToken;

        Map<String, Object> body = new Map<String, Object>{
            'mss_application_no' => mssApplicationNo
        };
        HttpRequest req = buildJsonRequest(XDEASY_BASE_URL + '/getData', body);
        req.setHeader('Authorization', bearer);

        HTTPResponse res = new Http().send(req);
        if (res.getStatusCode() == 200) {
            return (XDeasyGetDataResponse) JSON.deserialize(res.getBody(), XDeasyGetDataResponse.class);
        }
        throw new CalloutException('XDeasy getData failed. Status=' + res.getStatusCode() + ' Body=' + res.getBody());
    }

    // --- Helpers ---
    private static HttpRequest buildJsonRequest(String endpoint, Map<String, Object> body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(20000);
        System.debug(JSON.serialize(body));
        req.setBody(JSON.serialize(body));
        return req;
    }


    private static TokenResponse sendAuthRequest(HttpRequest req) {
        HTTPResponse res = new Http().send(req);
        if (res.getStatusCode() == 200) {
            String body = res.getBody();
            System.debug('Raw token JSON: ' + body);

            Map<String,Object> rootMap = 
                (Map<String,Object>) JSON.deserializeUntyped(body);
            Map<String,Object> dataMap = 
                (Map<String,Object>) rootMap.get('data');

            TokenData td = new TokenData();
            td.accessToken  = (String) dataMap.get('access_token');
            td.tokenType    = (String) dataMap.get('token_type');

            td.expiresIn    = ((Decimal) dataMap.get('expires_in')).intValue();
            td.refreshToken = (String) dataMap.get('refresh_token');

            TokenResponse tr = new TokenResponse();
            tr.status  = ((Decimal) rootMap.get('status')).intValue();
            tr.message = (String)  rootMap.get('message');
            tr.data    = td;
            return tr;
        }
        throw new CalloutException(
        'MSS Gateway callout failed. Status=' + res.getStatusCode()
        + ' Body=' + res.getBody());
    }
}