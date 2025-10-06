/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : wara.wangchai
**/
@isTest
public class COUploadDocumentRequestWrapperTest {
    @isTest
    static void testWrapperSerialization() {
        // สร้าง main wrapper
        COUploadDocumentRequestWrapper req = new COUploadDocumentRequestWrapper();
        req.mss_applicant_ref = 'APP123';
        req.applicant_type = 'Applicant';
        req.applicant_ref = 'APPLICANT001';
        req.guarantor_no = 'G001';
        req.applicant_name = 'John';
        req.applicant_middle_name = 'M';
        req.applicant_last_name = 'Doe';
        req.name_of_user = 'Jane';
        req.last_name_of_user = 'Smith';
        req.user_email = 'jane.smith@example.com';
        req.role = 'Officer';
        req.region = 'Bangkok';
        req.from_system = 'Salesforce';

        // สร้าง FilesWrapper
        COUploadDocumentRequestWrapper.FilesWrapper file = new COUploadDocumentRequestWrapper.FilesWrapper();
        file.file_name = 'contract.pdf';
        file.file_type = 'PDF';
        file.category_code = 'CAT01';
        file.document_code = 'DOC001';
        file.document_id = 'D12345';
        file.file_data = 'BASE64PDFDATA';
        file.action = 'Upload';

        req.files = file;

        // Serialize เป็น JSON
        String jsonString = JSON.serialize(req);
        System.debug('Serialized JSON => ' + jsonString);

        System.assert(jsonString.contains('APP123'));
        System.assert(jsonString.contains('contract.pdf'));

        // Deserialize กลับมาเป็น object
        COUploadDocumentRequestWrapper req2 = 
            (COUploadDocumentRequestWrapper) JSON.deserialize(jsonString, COUploadDocumentRequestWrapper.class);
    }
}