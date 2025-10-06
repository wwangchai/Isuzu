/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-27-2025
 * @last modified by  : wara.wangchai
**/
@RestResource(urlMapping='/assign_co')
global with sharing class COCreateWOService {
    
    @HttpPost
    global static COCreateWOResponseWrapper createWO() {
        COCreateWOResponseWrapper response = new COCreateWOResponseWrapper();
        response.account = new COCreateWOResponseWrapper.ResponseItem();
        response.address = new COCreateWOResponseWrapper.ResponseItem();
        response.application = new COCreateWOResponseWrapper.ResponseItem();
        response.wo = new COCreateWOResponseWrapper.ResponseItem();
        // อ่าน JSON request body
        String requestBody = RestContext.request.requestBody.toString();
        try {
            COCreateWORequestWrapper requestWrapper = 
                (COCreateWORequestWrapper) JSON.deserialize(requestBody, COCreateWORequestWrapper.class);
            Account acc = new Account();
            Address__c addr = new Address__c();
            Case app = new Case();
            WorkOrder wo = new WorkOrder();
            COCreateWORequestWrapper.AccountWrapper accWrap = requestWrapper.account;
            try {
                // ----- 1. Map Account -----                
                
                acc.Customer_Ref__c = accWrap.Customer_Ref;
                if (accWrap.Account_Record_Type == 'Individual') {
                    acc.FirstName = AesEncryptionUtil.decrypt(accWrap.FirstName);
                    acc.LastName = AesEncryptionUtil.decrypt(accWrap.LastName);
                    acc.Salutation = AesEncryptionUtil.decrypt(accWrap.Salutation);
                    acc.Nickname__c = AesEncryptionUtil.decrypt(accWrap.Nickname);
                    acc.MiddleName = AesEncryptionUtil.decrypt(accWrap.MiddleName);
                    acc.Suffix = AesEncryptionUtil.decrypt(accWrap.Suffix);
                } else {
                    acc.Name = AesEncryptionUtil.decrypt(accWrap.LastName);
                }
                //acc.RecordTypeId = getRecordTypeIdByName('Account', accWrap.Account_Record_Type);
                if (accWrap.Account_Record_Type == 'Individual') acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('PersonAccount').getRecordTypeId();
                else acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business_Account').getRecordTypeId();
                acc.Gender__c = accWrap.Gender;
                try {
                    acc.Date_of_Birth__c = Date.valueOf(AesEncryptionUtil.decrypt(accWrap.Date_of_Birth));
                } catch (Exception e) {}
                acc.Citizenship__c = accWrap.Citizenship;
                acc.Nationality__c = accWrap.Nationality;
                acc.Marital_Status__c = accWrap.Marital_Status;
                acc.Email__c = AesEncryptionUtil.decrypt(accWrap.Email);
                acc.Mobile_No__c = AesEncryptionUtil.decrypt(accWrap.Mobile_No);
                acc.Additional_Phone_1__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_1);
                acc.Additional_Phone_2__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_2);
                acc.Additional_Phone_3__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_3);
                acc.Additional_Phone_4__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_4);
                acc.Additional_Phone_5__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_5);
                acc.Additional_Phone_6__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_6);
                acc.Additional_Phone_7__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_7);
                acc.Additional_Phone_8__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_8);
                acc.Additional_Phone_9__c = AesEncryptionUtil.decrypt(accWrap.Additional_Phone_9);
                // acc.All_Phone__c = AesEncryptionUtil.decrypt(accWrap.Mobile_No);
                acc.Down_Payment_Amount__c = Double.valueOf(AesEncryptionUtil.decrypt(accWrap.Down_payment_Amount));                                
                acc.Photo_URL__c = accWrap.PhotoUrl;
                acc.ID_Card_Number__c = AesEncryptionUtil.decrypt(accWrap.ID_Card_Number);
                acc.Middle_Name_Eng__c = accWrap.Middle_Name_Eng;
                acc.First_Name_Eng__c = AesEncryptionUtil.decrypt(accWrap.First_Name_Eng);
                acc.Last_Name_Eng__c = AesEncryptionUtil.decrypt(accWrap.Last_Name_Eng);
                //acc.Source_from__c = accWrap.Source_from;
                
                // Upsert ด้วย External ID
                upsert acc ID_Card_Number__c;
                response.account.id = acc.Id;
                response.account.success = true;                                

            } catch (Exception e) {
                response.account.success = false;
                response.account.errors = e.getMessage();
            }
            String CAP_Application = '';
            try{
                // ----- 3. Map Case (Application) -----
                
                COCreateWORequestWrapper.ApplicationWrapper appWrap = requestWrapper.application;
                
                app.AccountId = acc.Id;
                app.Lease_Type__c = appWrap.Lease_Type;
                app.CAP_Application_No__c = appWrap.CAP_Application_Number;
                app.D_Easy_Application_Number__c = appWrap.D_Easy_Application_Number;
                User owner_name = [SELECT id FROM User WHERE Name = :AesEncryptionUtil.decrypt(appWrap.ApplicationOwner) LIMIT 1];
                app.OwnerId = owner_name.id;
                app.Down_Payment_Total__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_Total));
                app.Down_Payment_Total_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_Total_Percent));
                app.Down_Payment_R_T__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_R_T));
                app.Down_Payment_R_T_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_R_T_Percent));
                app.Down_Payment_STD__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_STD));
                app.Down_Payment_STD_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_STD_Percent));
                app.Down_Payment_LP__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_LP));
                app.Down_Payment_LP_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_LP_Percent));
                app.Include_LP__c = AesEncryptionUtil.decrypt(appWrap.Include_LP);
                app.Down_Payment_CI__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_CI));
                app.Down_Payment_CI_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(appWrap.Down_Payment_CI_Percent));
                app.Include_CI__c = AesEncryptionUtil.decrypt(appWrap.Include_CI); 
                app.Term_Months__c = AesEncryptionUtil.decrypt(appWrap.Term_Months);

                // if (!String.isEmpty(app.D_Easy_Application_Number__c)) upsert app D_Easy_Application_Number__c; // support both CAP and DEasy
                // else upsert app CAP_Application_No__c;
                // CAP_Application = app.CAP_Application_No__c != null? app.CAP_Application_No__c : app.D_Easy_Application_Number__c;
                if (!String.isEmpty(appWrap.CAP_Application_Number) && String.isEmpty(appWrap.D_Easy_Application_Number)) app.Application_Key__c = appWrap.CAP_Application_Number;
                else if (String.isEmpty(appWrap.CAP_Application_Number) && !String.isEmpty(appWrap.D_Easy_Application_Number)) app.Application_Key__c = appWrap.D_Easy_Application_Number;
                else {
                    List<Case> existingApplication = [SELECT Id, Application_Key__c From Case Where Application_Key__c = :appWrap.CAP_Application_Number OR Application_Key__c = :appWrap.D_Easy_Application_Number];
                    if (existingApplication.size() > 0) { // application has ever come in with CAP or D-Easy number so use existing key
                        app.Application_Key__c = existingApplication[0].Application_Key__c;
                    } else { // application comes with both CAP and D-Easy number so use CAP number as default
                        app.Application_Key__c = appWrap.CAP_Application_Number;
                    }
                }
                CAP_Application = app.Application_Key__c;
                upsert app Application_Key__c;

                // CAP_Application = app.D_Easy_Application_Number__c != null? app.D_Easy_Application_Number__c : app.CAP_Application_No__c;
                response.application.id = app.Id;
                response.application.success = true;
            } catch (Exception e) {
                response.application.success = false;
                response.application.errors = e.getMessage();
            }
            
            try {
                // ----- 2. Map Address -----
                
                COCreateWORequestWrapper.AddressWrapper addrWrap = requestWrapper.address;
                
                // addr.Account__c = acc.Id;
                // addr.Account__c = null;
                // addr.Application__c = app.Id;
                addr.Resident_Type__c = addrWrap.Resident_Type;
                addr.Address_Type__c = addrWrap.Address_Type;
                addr.House_No__c = AesEncryptionUtil.decrypt(addrWrap.House_No);
                addr.Moo__c = AesEncryptionUtil.decrypt(addrWrap.Moo);
                addr.Soi__c = AesEncryptionUtil.decrypt(addrWrap.Soi);
                addr.Tambon__c = AesEncryptionUtil.decrypt(addrWrap.Tambon);
                addr.Amphur_District__c = AesEncryptionUtil.decrypt(addrWrap.Amphur_District);
                addr.Road__c = AesEncryptionUtil.decrypt(addrWrap.Road);
                addr.Province__c = AesEncryptionUtil.decrypt(addrWrap.Province);
                addr.Postcode__c = AesEncryptionUtil.decrypt(addrWrap.Postcode);
                addr.Living_Since_Month__c = addrWrap.Living_Since_Month;
                addr.Living_Since_Year__c = addrWrap.Living_Since_Year;
                addr.Who_Signed__c = AesEncryptionUtil.decrypt(addrWrap.who_signed);
                // addr.Address_Key__c = CAP_Application + addr.Address_Type__c;
                if (!String.isEmpty(addrWrap.latitude)) addr.Latitude__c = addrWrap.latitude;
                if (!String.isEmpty(addrWrap.longitude)) addr.Longitude__c = addrWrap.longitude;
                for (Address_Lookup__c al : [SELECT Id From Address_Lookup__c Where TAMBON_CODE__c = :addr.Tambon__c AND AMPHUR_CODE__c = :addr.Amphur_District__c AND STATE_CODE__c = :addr.Province__c]) {
                    addr.Address_Lookup__c = al.Id;
                }                
                // // upsert application address
                // upsert addr Address_Key__c;
                // response.address.id = addr.Id;
                // response.address.success = true;
                // upsert account address
                // addr.Id = null;
                addr.Account__c = acc.Id;
                // addr.Application__c = null;
                addr.Address_Key__c = acc.ID_Card_Number__c + addr.Address_Type__c;
                upsert addr Address_Key__c;
                response.address.id = addr.Id;
                response.address.success = true;                
            } catch (Exception e) {
                response.address.success = false;
                response.address.errors = e.getMessage();
            }                       

            try {
                // ----- 4. Map Work Order -----
                
                COCreateWORequestWrapper.WorkOrderWrapper woWrap = requestWrapper.wo;
                
                wo.AccountId = acc.Id;
                if (accWrap.Account_Record_Type == 'Individual') {
                    wo.Customer_Name__c = acc.FirstName + ' ' + acc.LastName;
                    wo.Customer_Nickname__c = acc.Nickname__c;
                } else {
                    wo.Customer_Name__c = acc.Name;
                }
                // wo.Phone_Number_App__c = 
                wo.CaseId = app.Id;
                wo.Model_Description__c = woWrap.Model_description;
                wo.Down_Payment_Amount__c = Double.valueOf(AesEncryptionUtil.decrypt(woWrap.Down_Payment_Amount));
                wo.Down_Payment_Percent__c = Double.valueOf(AesEncryptionUtil.decrypt(woWrap.Down_payment_percent));
                wo.Installment_Amount__c = Double.valueOf(AesEncryptionUtil.decrypt(woWrap.Installment_amount));
                wo.Objective_of_HP__c = woWrap.Objective_of_HP;
                wo.Vehicle_Usage_Area__c = woWrap.Vehicle_usage_area;
                wo.Real_User__c = AesEncryptionUtil.decrypt(woWrap.Real_User);
                wo.Resident_type_AddressInfo__c = woWrap.Resident_type_AddressInfo;
                wo.Ownership_AddressInfo__c = woWrap.Ownership_AddressInfo;
                wo.Applicant_Type__c = woWrap.Applicant_Type;
                wo.AMLO_Risk__c = woWrap.AMLO_Risk;
                wo.AMLO_Reason__c = woWrap.AMLO_Reason;
                if (!String.isEmpty(woWrap.longitude)) {
                    wo.Longitude = Double.valueOf(woWrap.longitude);
                    wo.Longitude__c = Double.valueOf(woWrap.longitude);
                    wo.Longitude_3rdN1__c = Double.valueOf(woWrap.longitude);
                    wo.Longitude_3rdN2__c = Double.valueOf(woWrap.longitude);
                }
                if (!String.isEmpty(woWrap.latitude)) {
                    wo.Latitude = Double.valueOf(woWrap.latitude);
                    wo.Latitude__c = Double.valueOf(woWrap.latitude);
                    wo.Latitude_3rdN1__c = Double.valueOf(woWrap.latitude);
                    wo.Latitude_3rdN2__c = Double.valueOf(woWrap.latitude);
                }
                wo.URL_Google_Drive__c = woWrap.URL_Google_Drive;
                wo.FA_Rating__c = woWrap.mo_rating;
                wo.FA_Comment__c = woWrap.mo_comment;
                wo.Photo_URL__c = accWrap.PhotoUrl;
                wo.CAP_Work_Order_Id__c = woWrap.CAP_work_order_id;
                wo.Seq_Address_No_CAP__c = woWrap.Seq_address_no_cap;
                //wo.Seq_Address_No_Deasy__c = woWrap.seq_address_no_deasy;
                wo.Rental_Fare__c = AesEncryptionUtil.decrypt(woWrap.rental_fare);
                wo.Home_Value__c = AesEncryptionUtil.decrypt(woWrap.home_value);
                wo.Draw_Map_File_Link__c = woWrap.draw_map_file_link;
                wo.Cancel__c = woWrap.cancel;
                wo.Owner_Email__c = AesEncryptionUtil.decrypt(woWrap.owner_email);
                if (!String.isEmpty(wo.Owner_Email__c)) wo.Field_Investigate__c = true;
                wo.Remark_D_easy__c = woWrap.remark_deasy;
                //wo.Occupation__c = woWrap.occupation;
                //wo.Occupation_Group__c = woWrap.occupation_group;
                // wo.Occupation_Type__c = woWrap.occupation_type;
                // wo.Total_Profit__c = woWrap.total_profit;
                //wo.Customer_Ref__c = woWrap.Customer_Ref;
                wo.Job_Description__c = woWrap.Job_Description;
                wo.Position__c = woWrap.Position;
                wo.Industry__c = woWrap.Industry;
                wo.Business_Product__c = woWrap.Business_Product;
                wo.Address_Type__c = addr.Address_Type__c;
                // address information
                wo.House_No__c = addr.House_No__c;
                wo.Moo__c = addr.Moo__c;
                wo.Soi__c = addr.Soi__c;
                wo.Sub_District__c = addr.Tambon__c;
                wo.District__c = addr.Amphur_District__c;                
                wo.Road__c = addr.Road__c;
                wo.Province__c = addr.Province__c;
                wo.Postal_Code__c = addr.Postcode__c;
                // wo.Latitude__c = Double.valueOf(addr.Latitude__c);
                // wo.Longitude__c = Double.valueOf(addr.Longitude__c);
                // wo.Latitude = Double.valueOf(addr.Latitude__c);
                // wo.Longitude = Double.valueOf(addr.Longitude__c);   
                wo.Phone_Number_App__c = acc.Mobile_No__c;
                wo.Additional_Phone__c = acc.Additional_Phone_1__c;
                wo.Address_Phone__c = acc.Additional_Phone_2__c; 
                wo.Resident_Type_App__c = addr.Resident_Type__c;    
                // wo.Source_from__c =     
                // find address lookup
                for (Address_Lookup__c al : [SELECT Id From Address_Lookup__c Where TAMBON_CODE__c = :addr.Tambon__c AND AMPHUR_CODE__c = :addr.Amphur_District__c AND STATE_CODE__c = :addr.Province__c]) {
                    wo.Address_Lookup__c = al.Id;
                }
                // check wo status before before upsert
                List<WorkOrder> existingWO = [SELECT Id, Status From WorkOrder Where CAP_Work_Order_ID__c = :woWrap.CAP_work_order_id];
                Boolean isAllowedUpsert = true;
                if (existingWO.size() > 0) {
                    if (existingWO[0].Status == 'Canceled') isAllowedUpsert = true;
                    if (existingWO[0].Status == 'In Progress') isAllowedUpsert = false;
                    if (existingWO[0].Status == 'Completed') isAllowedUpsert = true;
                }
                if (isAllowedUpsert) {
                    upsert wo CAP_Work_Order_ID__c;
                    response.wo.id = wo.Id;
                    response.wo.success = true;
                } else {
                    response.wo.success = false;
                    response.wo.errors = 'Work order is in progress and it is not allowed to update.';
                }
                
                // Modified by Wara [18/08/2025]
                Applicant__c applicant;
                try {
                    applicant = new Applicant__c();
                    applicant.Account__r = new Account(ID_Card_Number__c = acc.ID_Card_Number__c);
                    // applicant.Application__r = new Case(CAP_Application_No__c = app.CAP_Application_No__c);
                    // applicant.Key__c = app.CAP_Application_No__c + acc.ID_Card_Number__c;
                    applicant.Application__r = new Case(CAP_Application_No__c = CAP_Application);
                    applicant.Key__c = CAP_Application + acc.ID_Card_Number__c;                    
                    applicant.Type__c = wo.Applicant_Type__c;
                    applicant.FirstName__c = acc.FirstName;
                    applicant.LastName__c = acc.LastName;
                    applicant.Nickname__c = acc.Nickname__c;
                    applicant.CardIDNo__c = acc.ID_Card_Number__c;
                    applicant.MobileNo__c = acc.Mobile_No__c;
                    applicant.AdditionalPhone1__c = acc.Additional_Phone_1__c;
                    applicant.MaritalStatus__c = acc.Marital_Status__c;
                    applicant.Work_Order__c = wo.Id;
                    if (accWrap.Account_Record_Type == 'Individual') applicant.Name = acc.FirstName + ' ' + acc.LastName;
                    else applicant.Name = acc.Name;
                    upsert applicant Key__c;

                    // upsert applicant address
                    addr.Id = null;
                    addr.Account__c = null;
                    addr.Applicant__c = applicant.Id;   
                    addr.Address_Key__c = applicant.Key__c + addr.Address_Type__c;
                    upsert addr Address_Key__c; 
                    // update from address in wo
                    wo.From_Address__c = addr.Id;
                    update wo;                    
                } catch(Exception e) {
                    System.debug(e.getMessage());
                } 

                // Map ไปที่ Occupation__c
                List<Occupation__c> occList = new List<Occupation__c>();
                
                for (COCreateWORequestWrapper.OccupationWrapper occData : woWrap.occupation_type) {
                    Occupation__c occ = new Occupation__c();
                    occ.Application__c = app.Id; // ลิงก์กับ WO
                    // occ.Key__c = app.CAP_Application_No__c + app.D_Easy_Application_Number__c + occData.occupation_type;
                    occ.Key__c = CAP_Application + occData.occupation_type + occData.career_group;
                    occ.Occupation_Type__c = occData.occupation_type;
                    occ.Career_Group__c = occData.career_group;
                    occ.Total_Profit__c = Double.valueOf(AesEncryptionUtil.decrypt(occData.total_profit));
                    occ.Job_Description__c = occData.Job_Description;
                    occ.Position__c = occData.Position;
                    occ.Industry__c = occData.Industry;
                    occ.Business_Product__c = occData.Business_Product;
                    occ.Applicant__c = applicant.Id;
                    occ.Company_Name__c = occData.Company_Name;
                    occList.add(occ);
                }
                
                if (!occList.isEmpty()) {
                    // ใช้ upsert โดยระบุ external ID field
                    upsert occList Key__c;
                }
                
            } catch (Exception e) {
                response.wo.success = false;
                response.wo.errors = e.getMessage();
            }            
            
        } catch (Exception e) {
            response.account.success = false;
            response.account.errors = e.getMessage();
        }
        
        // create integration log
        // Integration_Log__c log = new Integration_Log__c();
        // log.Direction__c = 'Inbound';
        // log.Endpoint_URL__c = '/services/apexrest/assign_co';
        // log.Request_Body__c = requestBody;
        // log.Response_Body__c = JSON.serialize(response);
        // log.Status_Code__c = '200';
        // log.Success__c = true;
        // log.Integration_Log_Type__c = 'Assign CO';
        // insert log;
        IntegrationErrorLogger.log('Inbound', '/services/apexrest/assign_co', requestBody, JSON.serialize(response), '200', null, null, 'Assign CO', true);

        return response;
    }
    
    /*private static Id getRecordTypeIdByName(String sObjectName, String recordTypeName) {
        Map<String, Schema.RecordTypeInfo> recordTypes = Schema.getGlobalDescribe().get(sObjectName).getDescribe().getRecordTypeInfosByName();
        if (recordTypes.containsKey(recordTypeName)) {
            return recordTypes.get(recordTypeName).getRecordTypeId();
        }
        return null;
    }*/
}