/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : wara.wangchai
**/
@isTest
private class COUploadDocumentServiceTest {

    /** Mock สำหรับ Success Response */
    private class SuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status_code":"200","message_status":"Upload success"}');
            res.setStatusCode(200);
            return res;
        }
    }

    /** Mock สำหรับ Error Response */
    private class ErrorMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status_code":"400","message_status":"Bad Request"}');
            res.setStatusCode(400);
            return res;
        }
    }

    /** Mock สำหรับ Exception */
    private class ExceptionMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // โยน exception เพื่อให้ไปเข้า catch block
            throw new CalloutException('Mocked callout exception');
        }
    }

    @isTest
    static void testSuccessCase() {
        // เตรียม test data (ไม่ต้อง insert mdt)
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        COUploadDocumentRequestWrapper req = new COUploadDocumentRequestWrapper();
        req.mss_applicant_ref = 'APP-001';
        req.applicant_type = 'Main';
        req.applicant_ref = 'APPL-123';
        req.guarantor_no = 'G1';
        req.applicant_name = 'John';
        req.applicant_middle_name = 'M';
        req.applicant_last_name = 'Doe';
        req.name_of_user = 'TestUser';
        req.last_name_of_user = 'LastUser';
        req.user_email = 'test@example.com';
        req.role = 'Manager';
        req.region = 'Bangkok';
        req.from_system = 'Salesforce';

        // สร้าง FilesWrapper
        COUploadDocumentRequestWrapper.FilesWrapper f = new COUploadDocumentRequestWrapper.FilesWrapper();
        f.file_name = 'test.pdf';
        f.file_type = 'PDF';
        f.category_code = 'CAT01';
        f.document_code = 'DOC01';
        f.document_id = '123456';
        f.file_data = 'BASE64CONTENT';
        f.action = 'UPLOAD';

        req.files = f;

        COUploadDocumentResponseWrapper res = COUploadDocumentService.uploadDocument(req);

        System.assertEquals('200', res.status_code);
        System.assertEquals('Upload success', res.message_status);
        Test.stopTest();
    }

    @isTest
    static void testErrorCase() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        COUploadDocumentRequestWrapper req = new COUploadDocumentRequestWrapper();
        req.mss_applicant_ref = 'APP-001';
        req.applicant_type = 'Main';
        req.applicant_ref = 'APPL-123';
        req.guarantor_no = 'G1';
        req.applicant_name = 'John';
        req.applicant_middle_name = 'M';
        req.applicant_last_name = 'Doe';
        req.name_of_user = 'TestUser';
        req.last_name_of_user = 'LastUser';
        req.user_email = 'test@example.com';
        req.role = 'Manager';
        req.region = 'Bangkok';
        req.from_system = 'Salesforce';

        // สร้าง FilesWrapper
        COUploadDocumentRequestWrapper.FilesWrapper f = new COUploadDocumentRequestWrapper.FilesWrapper();
        f.file_name = 'test.pdf';
        f.file_type = 'PDF';
        f.category_code = 'CAT01';
        f.document_code = 'DOC01';
        f.document_id = '123456';
        f.file_data = 'BASE64CONTENT';
        f.action = 'UPLOAD';

        req.files = f;

        COUploadDocumentResponseWrapper res = COUploadDocumentService.uploadDocument(req);

        System.assertEquals('400', res.status_code);
        System.assert(res.message_status.contains('Error'));
        Test.stopTest();
    }

    @isTest
    static void testExceptionCase() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExceptionMock());

       COUploadDocumentRequestWrapper req = new COUploadDocumentRequestWrapper();
        req.mss_applicant_ref = 'APP-001';
        req.applicant_type = 'Main';
        req.applicant_ref = 'APPL-123';
        req.guarantor_no = 'G1';
        req.applicant_name = 'John';
        req.applicant_middle_name = 'M';
        req.applicant_last_name = 'Doe';
        req.name_of_user = 'TestUser';
        req.last_name_of_user = 'LastUser';
        req.user_email = 'test@example.com';
        req.role = 'Manager';
        req.region = 'Bangkok';
        req.from_system = 'Salesforce';

        // สร้าง FilesWrapper
        COUploadDocumentRequestWrapper.FilesWrapper f = new COUploadDocumentRequestWrapper.FilesWrapper();
        f.file_name = 'test.pdf';
        f.file_type = 'PDF';
        f.category_code = 'CAT01';
        f.document_code = 'DOC01';
        f.document_id = '123456';
        f.file_data = 'BASE64CONTENT';
        f.action = 'UPLOAD';

        req.files = f;

        COUploadDocumentResponseWrapper res = COUploadDocumentService.uploadDocument(req);

        System.assertEquals('500', res.status_code);
        System.assert(res.message_status.contains('Exception'));
        Test.stopTest();
    }
}