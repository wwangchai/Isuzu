@isTest
private class MSSGatewayAuthServiceTest {

    // Mock HTTP Response สำหรับ token
    private class MockTokenResponse implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            // ตัวอย่าง JSON token
            String body = '{' +
                '"access_token":"fake-access-token",' +
                '"token_type":"Bearer",' +
                '"expires_in":3600,' +
                '"data":{"access_token":"fake-access-token"}' +
            '}';
            res.setBody(body);
            return res;
        }
    }

    @isTest
    static void testGetAuthTokenSuccess() {
        Test.setMock(HttpCalloutMock.class, new MockTokenResponse());

        Test.startTest();
        MSSGatewayAccessToken token = MSSGatewayAuthService.getAuthToken();
        Test.stopTest();

        System.assertNotEquals(null, token, 'Token should not be null');
        System.assertEquals('fake-access-token', token.data.access_token, 'Token value should match mock');
    }
}