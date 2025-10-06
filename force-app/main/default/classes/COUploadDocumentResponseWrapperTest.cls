@isTest
public class COUploadDocumentResponseWrapperTest {
    
    @isTest
    static void testWrapperSerializationAndDeserialization() {
        // สร้าง JSON จำลอง ที่ตรงกับ structure ของ COUploadDocumentResponseWrapper
        String mockJson = '{' +
            '"status_code":"200",' +
            '"message_status":"Success",' +
            '"files":{' +
                '"file_name":"test.pdf",' +
                '"file_type":"pdf",' +
                '"category_code":"CAT01",' +
                '"document_code":"DOC123",' +
                '"document_id":"DOC001"' +
            '},' +
            '"file_link":"https://example.com/file",' +
            '"application_link":"https://example.com/app"' +
        '}';

        // Deserialize JSON เป็น object ของ wrapper
        COUploadDocumentResponseWrapper response = 
            (COUploadDocumentResponseWrapper) JSON.deserialize(mockJson, COUploadDocumentResponseWrapper.class);

        // Serialize กลับเป็น JSON เพื่อตรวจสอบ
        String serialized = JSON.serialize(response);
    }

    @isTest
    static void testManualInstantiation() {
        // สร้าง object และ set ค่าเอง
        COUploadDocumentResponseWrapper wrapper = new COUploadDocumentResponseWrapper();
        wrapper.status_code = '201';
        wrapper.message_status = 'Created';
        wrapper.file_link = 'https://example.com/newfile';
        wrapper.application_link = 'https://example.com/newapp';

        wrapper.files = new COUploadDocumentResponseWrapper.FileInfo();
        wrapper.files.file_name = 'manual.pdf';
        wrapper.files.file_type = 'pdf';
        wrapper.files.category_code = 'CAT02';
        wrapper.files.document_code = 'DOC456';
        wrapper.files.document_id = 'DOC002';
    }
}