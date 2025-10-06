@isTest
private class CODocumentMasterServiceTest {

    // Mock HTTP Response สำหรับ callout ของ updateCO
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            // Fake JSON response ตามโครงสร้าง CODocumentMasterResponseWrapper
            String fakeResponse = '{'+
                '"status_code":"200",'+
                '"message_status":"SUCCESS",'+
                '"data":{'+
                    '"category":[{'+
                        '"category_code":"CAT01",'+
                        '"category_name":"Main Category",'+
                        '"status":"ACTIVE",'+
                        '"subcategory":[{'+
                            '"subcategory_code":"SUB01",'+
                            '"subcategory_type":"TYPE_A",'+
                            '"subcategory_doc_name":"Doc Name",'+
                            '"mapping_field":"FieldX",'+
                            '"mapping_value":"ValueX",'+
                            '"required":true,'+
                            '"required_for_role":"ADMIN",'+
                            '"prefix":"SUB",'+
                            '"subcategory":[{'+
                                '"subcategory_doc_code":"DOC001",'+
                                '"subcategory_doc_name":"Document A",'+
                                '"required":true,'+
                                '"prefix":"DOC"'+
                            '}]'+
                        '}]'+
                    '}],'+
                    '"associate":[{'+
                        '"associate_code":"AS001",'+
                        '"lease_type":"LEASE",'+
                        '"applicant_type":"PERSONAL",'+
                        '"customer_type":"VIP",'+
                        '"revision_no":"1",'+
                        '"effective_date":"2025-08-24T12:00:00.000Z",'+
                        '"remark":"Test Remark",'+
                        '"category_list":[{'+
                            '"category_code":"CAT01",'+
                            '"prefix":"C"'+
                        '}]'+
                    '}]'+
                '}'+
            '}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody(fakeResponse);
            return res;
        }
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

        List<string> req = new List<string>();
        req.add('2023-01-01');
        Test.startTest();
        // แทนการเรียก AuthService จริง ให้ mock token ผ่าน dependency injection
        List<CODocumentMasterService.Output> response;
        try {
            // เปลี่ยน COUpdateCOService ให้รับ token ผ่าน parameter หรือใช้ pattern DI
            response = CODocumentMasterService.process(req);
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            throw e;
        }
        Test.stopTest();
    }
}