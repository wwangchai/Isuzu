@isTest
private class MSSGatewayAccessTokenTest {

    @isTest
    static void testTokenDataAssignment() {
        // สร้าง MSSGatewayAccessToken instance
        MSSGatewayAccessToken token = new MSSGatewayAccessToken();
        token.status = 200;
        token.message = 'Success';
        
        // สร้าง TokenData instance (ใช้ static inner class)
        token.data = new MSSGatewayAccessToken.TokenData();
        token.data.access_token = 'fake-access-token';
        token.data.token_type = 'Bearer';
        token.data.expires_in = 3600;
        token.data.refresh_token = 'fake-refresh-token';

        // Assertions
        System.assertEquals(200, token.status, 'Status should match');
        System.assertEquals('Success', token.message, 'Message should match');
        System.assertNotEquals(null, token.data, 'Token data should not be null');
        System.assertEquals('fake-access-token', token.data.access_token, 'Access token should match');
        System.assertEquals('Bearer', token.data.token_type, 'Token type should match');
        System.assertEquals(3600, token.data.expires_in, 'Expires in should match');
        System.assertEquals('fake-refresh-token', token.data.refresh_token, 'Refresh token should match');
    }
}