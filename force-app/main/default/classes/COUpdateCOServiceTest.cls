@isTest
private class COUpdateCOServiceTest {

    // Mock HTTP Response สำหรับ callout ของ updateCO
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{"status":"success","message":"OK"}');
            return res;
        }
    }

    // Helper function สำหรับสร้าง request wrapper ตัวอย่าง
    private static COUpdateCORequestWrapper buildSampleRequest() {
        COUpdateCORequestWrapper req = new COUpdateCORequestWrapper();
        req.cap_application_no = 'CAP123';
        req.mss_application_no = 'MSS456';
        req.fa_owner = 'Test FA';
        req.submit_status = 1;

        req.general = new COUpdateCORequestWrapper.General();
        req.general.found_customer = true;
        req.general.mobile_number = '0812345678';

        req.occupation = new COUpdateCORequestWrapper.Occupation();
        COUpdateCORequestWrapper.OccupationGroupUeReForm ue = new COUpdateCORequestWrapper.OccupationGroupUeReForm();
        ue.career_group_code = 'UE01';
        ue.main_occupation = true;
        ue.business_name = 'My Shop';
        ue.total_income_before_deducting_costs = '10000';
        ue.profit = '5000';
        req.occupation.occupation_group_ue_re_form = new List<COUpdateCORequestWrapper.OccupationGroupUeReForm>{ ue };

        return req;
    }

    // Mock token object แทน MSSGatewayAccessToken
    private class FakeToken {
        public String access_token;
        public FakeToken(String token) {
            this.access_token = token;
        }
    }

    @isTest
    static void testUpdateCOSuccess() {
        // Set HTTP Mock
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // ใช้ token แบบ fake แทน MSSGatewayAccessToken
        FakeToken token = new FakeToken('fake-access-token');

        COUpdateCORequestWrapper req = buildSampleRequest();

        Test.startTest();
        // แทนการเรียก AuthService จริง ให้ mock token ผ่าน dependency injection
        String response;
        try {
            // เปลี่ยน COUpdateCOService ให้รับ token ผ่าน parameter หรือใช้ pattern DI
            response = COUpdateCOService.updateCO(req); 
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            throw e;
        }
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
        System.assert(response.contains('success'), 'Response should contain success');
    }
}