@IsTest
public class COCreateWOResponseWrapperTest {
    
    @IsTest
    static void testWrapperInitialization() {
        // สร้าง object หลัก
        COCreateWOResponseWrapper wrapper = new COCreateWOResponseWrapper();
        
        // สร้าง ResponseItem ตัวอย่าง
        COCreateWOResponseWrapper.ResponseItem accountItem = new COCreateWOResponseWrapper.ResponseItem();
        accountItem.id = '001xx000003DGbY';
        accountItem.success = true;
        accountItem.errors = null;
        
        COCreateWOResponseWrapper.ResponseItem addressItem = new COCreateWOResponseWrapper.ResponseItem();
        addressItem.id = 'a0Bxx000001XYZ';
        addressItem.success = false;
        addressItem.errors = 'Invalid Address';
        
        COCreateWOResponseWrapper.ResponseItem appItem = new COCreateWOResponseWrapper.ResponseItem();
        appItem.id = 'a1Cxx000004LMN';
        appItem.success = true;
        appItem.errors = null;
        
        COCreateWOResponseWrapper.ResponseItem woItem = new COCreateWOResponseWrapper.ResponseItem();
        woItem.id = 'a2Dxx000006PQR';
        woItem.success = false;
        woItem.errors = 'Work Order failed';
        
        // ใส่ค่าเข้า wrapper
        wrapper.account = accountItem;
        wrapper.address = addressItem;
        wrapper.application = appItem;
        wrapper.wo = woItem;
        
        // Assert ว่าค่า set และ get ได้ถูกต้อง
        System.assertEquals('001xx000003DGbY', wrapper.account.id);
        System.assertEquals(true, wrapper.account.success);
        System.assertEquals(null, wrapper.account.errors);
        
        System.assertEquals('a0Bxx000001XYZ', wrapper.address.id);
        System.assertEquals(false, wrapper.address.success);
        System.assertEquals('Invalid Address', wrapper.address.errors);
        
        System.assertEquals('a1Cxx000004LMN', wrapper.application.id);
        System.assertEquals(true, wrapper.application.success);
        System.assertEquals(null, wrapper.application.errors);
        
        System.assertEquals('a2Dxx000006PQR', wrapper.wo.id);
        System.assertEquals(false, wrapper.wo.success);
        System.assertEquals('Work Order failed', wrapper.wo.errors);
    }
}