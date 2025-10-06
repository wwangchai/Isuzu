@IsTest
public class COUpdateCOResponseWrapperTest {
    
    @IsTest
    static void testResponseWrapper() {
        // สร้าง instance ของ Response Wrapper
        COUpdateCOResponseWrapper response = new COUpdateCOResponseWrapper();
        response.status = 'SUCCESS';
        response.message = 'CO updated successfully';

        // ตรวจสอบค่าที่เซ็ตเข้าไป
        System.assertEquals('SUCCESS', response.status, 'Status should match');
        System.assertEquals('CO updated successfully', response.message, 'Message should match');
    }
}