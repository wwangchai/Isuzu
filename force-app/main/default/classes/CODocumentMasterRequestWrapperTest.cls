@IsTest
private class CODocumentMasterRequestWrapperTest {
    @IsTest
    static void testWrapperSerialization() {
        // สร้าง request หลัก
        CODocumentMasterRequestWrapper req = new CODocumentMasterRequestWrapper();
        req.inquiry_date = '1990-01-01';
    }
}