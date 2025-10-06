@isTest
global class COUpdateCOMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        // ต้อง return JSON object ตรงกับ COUpdateCOResponseWrapper
        res.setBody('{"status":"success","message":"CO updated successfully"}');
        return res;
    }
}