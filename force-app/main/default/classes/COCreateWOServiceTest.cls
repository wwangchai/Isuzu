@isTest
private class COCreateWOServiceTest {

    @isTest
    static void testCreateWO() {
        // Create mock request data
        COCreateWORequestWrapper.AccountWrapper acc = new COCreateWORequestWrapper.AccountWrapper();
        acc.FirstName = AesEncryptionUtil.encrypt('วิชาญ');
        acc.LastName = AesEncryptionUtil.encrypt('สมชาย');
        acc.Salutation = AesEncryptionUtil.encrypt('คุณ');
        acc.Account_Record_Type = 'Individual';
        acc.First_Name_Eng = AesEncryptionUtil.encrypt('Wichan');
        acc.Last_Name_Eng = AesEncryptionUtil.encrypt('Somchai');
        acc.Gender = 'Male';
        acc.Date_of_Birth = AesEncryptionUtil.encrypt('1987-3-15');
        acc.Nickname = AesEncryptionUtil.encrypt('เบียร์');
        acc.Citizenship = 'Thai';
        acc.Nationality = 'Thai';
        acc.Marital_Status = 'Single';
        acc.Email = AesEncryptionUtil.encrypt('wichan.somchai@example.com');
        acc.Mobile_No = AesEncryptionUtil.encrypt('0812345678');
        acc.Down_payment_Amount = AesEncryptionUtil.encrypt('150000');
        acc.ID_Card_Number = AesEncryptionUtil.encrypt('1101701234567');
        acc.Middle_Name_Eng = AesEncryptionUtil.encrypt('');
        acc.MiddleName = AesEncryptionUtil.encrypt('');
        acc.Suffix = '';

        COCreateWORequestWrapper.AddressWrapper address = new COCreateWORequestWrapper.AddressWrapper();
        address.Resident_Type = '';
        address.Address_Type = 'Office';
        address.House_No = AesEncryptionUtil.encrypt('123/4');
        address.Moo = AesEncryptionUtil.encrypt('5');
        address.Soi = AesEncryptionUtil.encrypt('Soi Sukjai');
        address.Tambon = AesEncryptionUtil.encrypt('บางนา');
        address.Amphur_District = AesEncryptionUtil.encrypt('บางนา');
        address.Road = AesEncryptionUtil.encrypt('สุขุมวิท');
        address.Province = AesEncryptionUtil.encrypt('กรุงเทพมหานคร');
        address.Postcode = AesEncryptionUtil.encrypt('10260');
        address.Living_Since_Month = '06';
        address.Living_Since_Year = '2019';
        address.who_signed = AesEncryptionUtil.encrypt('วิชาญ สมชาย');

        COCreateWORequestWrapper.ApplicationWrapper app = new COCreateWORequestWrapper.ApplicationWrapper();
        app.Lease_Type = 'New';
        app.CAP_Application_Number = 'CAP-TH-20250729001';
        app.ApplicationOwner = AesEncryptionUtil.encrypt(UserInfo.getName());
        app.Down_Payment_Total = AesEncryptionUtil.encrypt('150000');
        app.Down_Payment_Total_Percent = AesEncryptionUtil.encrypt('25');
        app.Down_Payment_R_T = AesEncryptionUtil.encrypt('50000');
        app.Down_Payment_R_T_Percent = AesEncryptionUtil.encrypt('8.33');
        app.Down_Payment_STD = AesEncryptionUtil.encrypt('60000');
        app.Down_Payment_STD_Percent = AesEncryptionUtil.encrypt('10');
        app.Down_Payment_LP = AesEncryptionUtil.encrypt('20000');
        app.Down_Payment_LP_Percent = AesEncryptionUtil.encrypt('3.33');
        app.Include_LP = AesEncryptionUtil.encrypt('true');
        app.Down_Payment_CI = AesEncryptionUtil.encrypt('20000');
        app.Down_Payment_CI_Percent = AesEncryptionUtil.encrypt('3.33');
        app.Include_CI = AesEncryptionUtil.encrypt('true');
        app.Term_Months = AesEncryptionUtil.encrypt('60');

        COCreateWORequestWrapper.WorkOrderWrapper wo = new COCreateWORequestWrapper.WorkOrderWrapper();
        wo.Model_description = 'Isuzu D-MAX 1.9 Ddi Z';
        wo.Down_Payment_Amount = AesEncryptionUtil.encrypt('150000');
        wo.Down_payment_percent = AesEncryptionUtil.encrypt('25');
        wo.Installment_amount = AesEncryptionUtil.encrypt('10500');
        wo.Objective_of_HP = 'Personal Use';
        wo.Vehicle_usage_area = 'กรุงเทพมหานคร';
        wo.Real_User = AesEncryptionUtil.encrypt('วิชาญ สมชาย');
        wo.Resident_type_AddressInfo = '';
        wo.Ownership_AddressInfo = 'เจ้าบ้าน';
        wo.Applicant_Type = 'Borrower';
        wo.AMLO_Risk = 'Low';
        wo.AMLO_Reason = 'No suspicious activity, clean credit record';
        wo.longitude = '100.610145';
        wo.latitude = '13.667182';
        wo.URL_Google_Drive = 'https://drive.google.com/drive/folders/sample-docs';
        wo.mo_rating = '4';
        wo.mo_comment = 'Applicant verified. Residence and occupation confirmed.';
        //wo.customer_photo = 'https://example.com/photos/wichan-verification.jpg';
        wo.CAP_work_order_id = 'WO-CAP-20250729-0001';
        wo.Seq_address_no_cap = '001';
        //wo.seq_address_no_deasy = 'A001';
        wo.rental_fare = AesEncryptionUtil.encrypt('0');
        wo.home_value = AesEncryptionUtil.encrypt('3500000');
        wo.draw_map_file_link = 'https://example.com/maps/home-location.jpg';
        wo.cancel = 'false';
        wo.owner_email = AesEncryptionUtil.encrypt('wichan.somchai@example.com');
        wo.remark_deasy = 'No issues during site visit.';
       	//wo.occupation = 'Sales Executive';
        //wo.occupation_group = 'Private Sector';
        //wo.occupation_type = '01';
        //wo.total_profit = '420000';

        COCreateWORequestWrapper req = new COCreateWORequestWrapper();
        req.account = acc;
        req.address = address;
        req.application = app;
        req.wo = wo;

        Test.startTest();
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(req));
        COCreateWOResponseWrapper res = COCreateWOService.createWO();
        Test.stopTest();

        /*System.assert(res != null);
        System.assert(res.account.success);
        System.assert(res.application.success);
        System.assert(res.address.success);
        System.assert(res.wo.success);*/
    }
}