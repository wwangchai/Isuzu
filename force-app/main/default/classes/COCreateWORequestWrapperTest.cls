@IsTest
private class COCreateWORequestWrapperTest {
    
    @IsTest
    static void testWrapperSerialization() {
        // สร้าง request หลัก
        COCreateWORequestWrapper req = new COCreateWORequestWrapper();
        
        // สร้าง account
        req.account = new COCreateWORequestWrapper.AccountWrapper();
        req.account.FirstName = 'วิชาญ';
        req.account.LastName = 'ใจดี';
        req.account.Salutation = 'Mr.';
        req.account.Account_Record_Type = 'Individual';
        req.account.First_Name_Eng = 'Wichan';
        req.account.Last_Name_Eng = 'Jaidee';
        req.account.Gender = 'Male';
        req.account.Date_of_Birth = '1990-01-01';
        req.account.Nickname = 'Nick';
        req.account.Citizenship = 'TH';
        req.account.Nationality = 'TH';
        req.account.Marital_Status = 'Single';
        req.account.Email = 'test@example.com';
        req.account.Mobile_No = '0812345678';
        req.account.Down_payment_Amount = '10000';
        req.account.ID_Card_Number = '1234567890123';
        req.account.Source_from = 'App';

        // สร้าง address
        req.address = new COCreateWORequestWrapper.AddressWrapper();
        req.address.Resident_Type = 'OWN';
        req.address.Address_Type = 'Present';
        req.address.House_No = '123';
        req.address.Moo = '5';
        req.address.Soi = 'Soi Test';
        req.address.Tambon = 'Subdistrict';
        req.address.Amphur_District = 'District';
        req.address.Road = 'Main Road';
        req.address.Province = 'Bangkok';
        req.address.Postcode = '10110';
        req.address.Living_Since_Month = '01';
        req.address.Living_Since_Year = '2010';
        req.address.latitude = '13.7563';
        req.address.longitude = '100.5018';

        // สร้าง application
        req.application = new COCreateWORequestWrapper.ApplicationWrapper();
        req.application.Lease_Type = 'Lease';
        req.application.CAP_Application_Number = 'CAP123456';
        req.application.ApplicationOwner = 'FA01';
        req.application.Down_Payment_Total = '50000';
        req.application.Down_Payment_Total_Percent = '10';
        req.application.Down_Payment_R_T = '20000';
        req.application.Down_Payment_R_T_Percent = '5';
        req.application.Down_Payment_STD = '30000';
        req.application.Down_Payment_STD_Percent = '5';
        req.application.Down_Payment_LP = '10000';
        req.application.Down_Payment_LP_Percent = '2';
        req.application.Include_LP = 'Y';
        req.application.Down_Payment_CI = '5000';
        req.application.Down_Payment_CI_Percent = '1';
        req.application.Include_CI = 'Y';
        req.application.Term_Months = '36';
        req.application.D_Easy_Application_Number = 'DEASY001';

        // สร้าง work order
        req.wo = new COCreateWORequestWrapper.WorkOrderWrapper();
        req.wo.Model_description = 'Motorcycle';
        req.wo.Down_Payment_Amount = '5000';
        req.wo.Down_payment_percent = '5';
        req.wo.Installment_amount = '2000';
        req.wo.Objective_of_HP = 'Personal';
        req.wo.Vehicle_usage_area = 'Bangkok';
        req.wo.Real_User = 'Yes';
        req.wo.Resident_type_AddressInfo = 'OWN';
        req.wo.Ownership_AddressInfo = 'SELF';
        req.wo.Applicant_Type = 'Individual';
        req.wo.AMLO_Risk = 'Low';
        req.wo.AMLO_Reason = 'Normal';
        req.wo.latitude = '13.75';
        req.wo.longitude = '100.50';
        req.wo.URL_Google_Drive = 'http://drive.test/file';
        req.wo.mo_rating = '5';
        req.wo.mo_comment = 'Good';
        req.wo.CAP_work_order_id = 'WO123';
        req.wo.Seq_address_no_cap = '1';
        req.wo.rental_fare = '2000';
        req.wo.home_value = '500000';
        req.wo.draw_map_file_link = 'http://map.test/file';
        req.wo.cancel = 'N';
        req.wo.owner_email = 'owner@test.com';
        req.wo.remark_deasy = 'Remark here';
        req.wo.Customer_Ref = 'CUST001';
        req.wo.Job_Description = 'Developer';
        req.wo.Position = 'Engineer';
        req.wo.Industry = 'IT';
        req.wo.Business_Product = 'Software';

        // occupation list
        COCreateWORequestWrapper.OccupationWrapper occ = new COCreateWORequestWrapper.OccupationWrapper();
        occ.occupation_type = 'EMP';
        occ.career_group = 'Tech';
        occ.total_profit = '20000';
        occ.Job_Description = 'Dev';
        occ.Position = 'Junior';
        occ.Industry = 'IT';
        occ.Business_Product = 'App';

        req.wo.occupation_type = new List<COCreateWORequestWrapper.OccupationWrapper>{ occ };

        // === Serialize & Deserialize ===
        String jsonStr = JSON.serialize(req);
        System.debug('Serialized JSON: ' + jsonStr);

        COCreateWORequestWrapper req2 = 
            (COCreateWORequestWrapper) JSON.deserialize(jsonStr, COCreateWORequestWrapper.class);

        // === Assert ===
        System.assertEquals(req.account.FirstName, req2.account.FirstName);
        System.assertEquals(req.address.House_No, req2.address.House_No);
        System.assertEquals(req.application.CAP_Application_Number, req2.application.CAP_Application_Number);
        System.assertEquals(req.wo.Model_description, req2.wo.Model_description);
        System.assertEquals(req.wo.occupation_type[0].occupation_type, req2.wo.occupation_type[0].occupation_type);
    }
}