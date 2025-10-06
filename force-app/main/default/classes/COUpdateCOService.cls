/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-26-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COUpdateCOService {

    public class Input {
        @InvocableVariable
        public Account account;
        @InvocableVariable
        public Case application;
        @InvocableVariable
        public WorkOrder workOrder;
        @InvocableVariable
        public Applicant__c applicant;
        @InvocableVariable
        public Address__c address;
        @InvocableVariable
        public List<Occupation__c> occupations;
        @InvocableVariable
        public String tempUserSessionId;
    }

    public class Output {
        @InvocableVariable
        public String endpoint;
        @InvocableVariable
        public String statusCode;
        @InvocableVariable
        public String requestBody;
        @InvocableVariable
        public String responseBody;
    }

    private static String TEMP_USER_SESSION_ID;

    @InvocableMethod
    public static List<Output> process(List<Input> input) {
        COUpdateCORequestWrapper requestWrapper = new COUpdateCORequestWrapper();
        Account account = input[0].account;
        Case application = input[0].application;
        WorkOrder workOrder = input[0].workOrder;
        Applicant__c applicant = input[0].applicant;
        Address__c address = input[0].address;
        TEMP_USER_SESSION_ID = input[0].tempUserSessionId;
        List<Occupation__c> occupations = input[0].occupations;
        Occupation__c occupationSalaryMan = new Occupation__c();
        Occupation__c occupationAgricultural = new Occupation__c();
        Occupation__c occupationUeRe = new Occupation__c();
        for (Master_Career_Group_with_Income_Group__c mci : [SELECT Career_Group_Code__c, Income_Group__c From Master_Career_Group_with_Income_Group__c]) {
            for (Occupation__c o : occupations) {
                if (mci.Career_Group_Code__c == o.Career_Group__c) {
                    if (mci.Income_Group__c == 'Salaryman') {
                        occupationSalaryMan = o;
                    } else if (mci.Income_Group__c == 'Agriculture') {
                        occupationAgricultural = o;
                    } else if (mci.Income_Group__c == 'UE/RE') {
                        occupationUeRe = o;
                    }
                }
            }
        }
        // mapping field and value
        requestWrapper.cap_application_no = application.CAP_Application_No__c;
        requestWrapper.mss_application_no = application.D_Easy_Application_Number__c;
        requestWrapper.fa_owner = application.Owner_Name__c;
        requestWrapper.amlo_risk = workOrder.AMLO_Risk__c;
        requestWrapper.amlo_risk_reason = workOrder.AMLO_Reason__c;
        requestWrapper.submit_status = Integer.valueOf(workOrder.Submit_Status__c);
        requestWrapper.submit_date = String.valueOf(Date.today());
        requestWrapper.wo_url = '';
        requestWrapper.mss_co_user_name = AesEncryptionUtil.encrypt(workOrder.Owner_Name__c);
        requestWrapper.mss_work_order_number = workOrder.WorkOrderNumber;
        COUpdateCORequestWrapper.General general = new COUpdateCORequestWrapper.General();
        general.customer_photo = workOrder.Photo_URL__c;
        general.found_customer = workOrder.Found_Customer__c == 'true'? true : false;
        general.found_customer_reason = workOrder.Not_found_customer_reason__c;
        general.url_google_drive = workOrder.URL_Google_Drive__c;
        general.investigate_place = AesEncryptionUtil.encrypt('');
        general.mobile_number = AesEncryptionUtil.encrypt(workOrder.Phone_Number_App__c);
        general.additional_phone_1 = workOrder.Additional_Phone__c;
        general.additional_phone_2 = workOrder.Address_Phone__c;
        general.model_description = workOrder.Model_description__c;
        general.down_payment_amount = AesEncryptionUtil.encrypt(workOrder.Down_Payment_Amount__c + '');
        general.down_payment_percent = AesEncryptionUtil.encrypt(workOrder.Down_payment_percent__c + '');
        general.installment_amount = AesEncryptionUtil.encrypt(workOrder.Installment_amount__c + '');    
        COUpdateCORequestWrapper.VehicleUsageInformation vehicleUsageInformation = new COUpdateCORequestWrapper.VehicleUsageInformation();
        vehicleUsageInformation.objective_of_hp_original = workOrder.Objective_of_HP__c;
        vehicleUsageInformation.validity_of_objective_of_hp = workOrder.CO_Result_Objective_of_HP__c;
        vehicleUsageInformation.objective_of_hp_new = workOrder.Reason_CO_CarUsage_Objective_of_HP__c;
        vehicleUsageInformation.vehicle_usage_area_original = workOrder.Vehicle_usage_area__c;
        vehicleUsageInformation.validity_of_vehicle_usage_area = workOrder.CO_Result_Vehicle_usage_area__c;
        vehicleUsageInformation.vehicle_usage_area_new = workOrder.Reason_CO_CarUsage_Vehicle_usage_area__c;
        vehicleUsageInformation.parking_place = workOrder.Parking_place__c;
        vehicleUsageInformation.real_user_original = AesEncryptionUtil.encrypt(workOrder.Real_User__c);
        vehicleUsageInformation.validity_of_real_user = workOrder.CO_Result_Real_User__c;
        vehicleUsageInformation.real_user_new = AesEncryptionUtil.encrypt(workOrder.Reason_CO_CarUsage_Real_User__c);
        vehicleUsageInformation.how_many_other_cars = workOrder.Other_Cars__c;
        vehicleUsageInformation.other_cars_brand = workOrder.Brand_of_car__c;
        vehicleUsageInformation.types_of_parking_spaces = workOrder.Type_of_parking_area__c;
        vehicleUsageInformation.specify_parking_place = workOrder.Type_of_Parking_Area_Other__c;
        vehicleUsageInformation.parking_rental_fee = workOrder.Parking_area_rent_price__c;
        vehicleUsageInformation.describe_parking_location = workOrder.Describe_The_Parking_Location__c;  
        COUpdateCORequestWrapper.InvestigatedPlaceInformation investigatedPlaceInformation = new COUpdateCORequestWrapper.InvestigatedPlaceInformation();
        investigatedPlaceInformation.validity_of_work_or_live_here = workOrder.currently_residing_AddressInfo__c;
        investigatedPlaceInformation.work_or_live_here_new = workOrder.Reason_CO_AddressInfo_currently_residing__c;
        investigatedPlaceInformation.correctness_of_address = workOrder.Address_is_Correct_AddressInfo__c;
        investigatedPlaceInformation.incorrect_address_reason = workOrder.Reason_CO_AddressInfo_is_Correct_Address__c;
        investigatedPlaceInformation.correctness_of_ownership_original = workOrder.Ownership_AddressInfo__c;
        investigatedPlaceInformation.correctness_of_ownership_new = workOrder.Reason_CO_AddressInfo_Householder_Correc__c;
        investigatedPlaceInformation.correctness_of_ownership = workOrder.Householder_Correctness_AddressInfo__c;
        investigatedPlaceInformation.length_of_residence_original = workOrder.Stay__c;
        investigatedPlaceInformation.validity_of_length_of_residence = workOrder.Living_since_resident_AddressInfo__c;
        investigatedPlaceInformation.length_of_residence_new = workOrder.Reason_CO_AddressInfo_Living_since__c;
        investigatedPlaceInformation.local_resident_original = '';
        investigatedPlaceInformation.validity_of_local_resident = workOrder.Local_resident_AddressInfo__c;
        investigatedPlaceInformation.local_resident_new = workOrder.Reason_CO_AddressInfo_Local_resident__c;
        investigatedPlaceInformation.type_of_place_code = workOrder.Resident_type_AddressInfo__c;
        investigatedPlaceInformation.place_condition_code = workOrder.Resident_condition_AddressInfo__c;
        // investigatedPlaceInformation.property_type_code = '';
        // investigatedPlaceInformation.residence_type_code = '';
        investigatedPlaceInformation.live_with = workOrder.Living_with_AddressInfo__c;
        investigatedPlaceInformation.landmark = workOrder.Landmark_AddressInfo__c;
        investigatedPlaceInformation.number_of_family_member = Integer.valueOf(workOrder.Number_of_family_members_AddressInfo__c);      
        COUpdateCORequestWrapper.Applicant requestApplicant = new COUpdateCORequestWrapper.Applicant();
        requestApplicant.xdeasy_customer_ref = account.Customer_Ref__c;
        requestApplicant.customer_id = AesEncryptionUtil.encrypt(account.ID_Card_Number__c);
        requestApplicant.customer_type = account.Customer_Type__c;
        requestApplicant.marital_status_code = account.Marital_Status__c;
        requestApplicant.thai_title_code = account.Salutation;
        requestApplicant.customer_name_th = AesEncryptionUtil.encrypt(account.FirstName);
        requestApplicant.customer_last_name_th = AesEncryptionUtil.encrypt(account.LastName);
        requestApplicant.customer_nickname_th = AesEncryptionUtil.encrypt(account.Nickname__c);
        requestApplicant.eng_title_code = account.salutation;
        requestApplicant.customer_name_en = AesEncryptionUtil.encrypt(account.First_Name_Eng__c);
        requestApplicant.customer_last_name_en = AesEncryptionUtil.encrypt(account.Last_Name_Eng__c);
        requestApplicant.customer_nickname_en = '';
        requestApplicant.applicant_type = applicant.Type__c;
        requestApplicant.email = AesEncryptionUtil.encrypt(account.Email__c);
        requestApplicant.customer_photo = workOrder.Photo_URL__c;
        requestApplicant.fa_name = AesEncryptionUtil.encrypt(application.Owner_Name__c);  
        COUpdateCORequestWrapper.Address requestAddress = new COUpdateCORequestWrapper.Address();
        requestAddress.address_id = workOrder.CAP_Work_Order_ID__c;
        requestAddress.address_type = workOrder.Address_Type__c;
        requestAddress.seq_no = Integer.valueOf(workOrder.SEQ_Address_No_CAP__c);
        requestAddress.house_no = AesEncryptionUtil.encrypt(workOrder.House_No__c);
        requestAddress.building = AesEncryptionUtil.encrypt('');
        requestAddress.moo = AesEncryptionUtil.encrypt(workOrder.Moo__c);
        requestAddress.village = AesEncryptionUtil.encrypt('');
        requestAddress.soi = AesEncryptionUtil.encrypt(workOrder.Soi__c);
        requestAddress.street = AesEncryptionUtil.encrypt(workOrder.Road__c);
        // requestAddress.tambon_sub_district_code = AesEncryptionUtil.encrypt(workOrder.);
        // requestAddress.amphur_district_code = AesEncryptionUtil.encrypt(workOrder.);
        // requestAddress.province_code = AesEncryptionUtil.encrypt(workOrder.);
        // requestAddress.country_code = AesEncryptionUtil.encrypt(workOrder.);
        // requestAddress.post_code = AesEncryptionUtil.encrypt(workOrder.);
        requestAddress.rental_fare = AesEncryptionUtil.encrypt(workOrder.Rental_Fare__c);
        requestAddress.home_value = AesEncryptionUtil.encrypt(workOrder.Home_Value__c);
        requestAddress.living_since_year = address.Living_Since_Year__c;
        requestAddress.living_since_month = address.Living_Since_Month__c;
        requestAddress.time_in_year = Integer.valueOf(address.Time_in_Month__c);
        requestAddress.time_in_month = Integer.valueOf(address.Time_in_Year__c);
        requestAddress.draw_map_file = workOrder.Draw_Map_File_Link__c;
        requestAddress.longitude = String.valueOf(workOrder.Longitude__c);
        requestAddress.latitude = String.valueOf(workOrder.Latitude__c);    
        COUpdateCORequestWrapper.Occupation occupation = new COUpdateCORequestWrapper.Occupation();
        occupation.occupation_group_salary_man_form = new List<COUpdateCORequestWrapper.OccupationGroupSalaryManForm>();
        occupation.occupation_group_agricultural_form = new List<COUpdateCORequestWrapper.OccupationGroupAgriculturalForm>();
        occupation.occupation_group_ue_re_form = new List<COUpdateCORequestWrapper.OccupationGroupUeReForm>();
        COUpdateCORequestWrapper.OccupationGroupSalaryManForm occupationGroupSalaryManForm = new COUpdateCORequestWrapper.OccupationGroupSalaryManForm();
        occupationGroupSalaryManForm.career_group_code = occupationSalaryMan.Career_Group__c;
        occupationGroupSalaryManForm.main_occupation = occupationSalaryMan.occupation_Type__c;
        occupationGroupSalaryManForm.position = occupationSalaryMan.Position__c;
        occupationGroupSalaryManForm.industry = occupationSalaryMan.Industry__c;
        occupationGroupSalaryManForm.business_product = occupationSalaryMan.Business_Product__c;
        occupationGroupSalaryManForm.job_description = occupationSalaryMan.Job_Description__c;
        occupationGroupSalaryManForm.company_name = occupationSalaryMan.Company_Name__c;
        // occupationGroupSalaryManForm.salary_of_main_occupation_1st_month = AesEncryptionUtil.encrypt(occupationSalaryMan.Total_Monthly_Income_Baht__c);
        // occupationGroupSalaryManForm.salary_of_main_occupation_2nd_month = AesEncryptionUtil.encrypt(occupationSalaryMan.Total_Monthly_Income_Baht_2__c);
        // occupationGroupSalaryManForm.salary_of_main_occupation_3rd_month = AesEncryptionUtil.encrypt(occupationSalaryMan.Total_monthly_Income_Baht_3__c);
        // occupationGroupSalaryManForm.average_bonus_per_month = AesEncryptionUtil.encrypt(occupationSalaryMan.Monthly_Average_Bonus__c);
        // occupationGroupSalaryManForm.average_salary_per_month = AesEncryptionUtil.encrypt(occupationSalaryMan.Total_Monthly_Avg_Income__c);        
        COUpdateCORequestWrapper.OccupationGroupAgriculturalForm occupationGroupAgriculturalForm = new COUpdateCORequestWrapper.OccupationGroupAgriculturalForm();
        occupationGroupAgriculturalForm.career_group_code = occupationAgricultural.Career_Group__c;
        occupationGroupAgriculturalForm.main_occupation = occupationAgricultural.Occupation_Type__c;
        occupationGroupAgriculturalForm.position = occupationAgricultural.Position__c;
        occupationGroupAgriculturalForm.industry = occupationAgricultural.Industry__c;
        occupationGroupAgriculturalForm.business_product = occupationAgricultural.Business_Product__c;
        occupationGroupAgriculturalForm.job_description = occupationAgricultural.Job_Description__c;
        occupationGroupAgriculturalForm.company_name = occupationAgricultural.Company_Name__c;
        // occupationGroupAgriculturalForm.product_place = occupationAgricultural.Location_of_Agriculture__c;
        // occupationGroupAgriculturalForm.harvesting_time_per_year = occupationAgricultural.Number_of_Havest_cycle_per_year__c;
        // occupationGroupAgriculturalForm.number_of_types_of_agricultural_products = occupationAgricultural.Production_Volume_per_cycle__c;
        // occupationGroupAgriculturalForm.selling_price = AesEncryptionUtil.encrypt(occupationAgricultural.Selling_Price_per_unit__c);
        // occupationGroupAgriculturalForm.other_price = AesEncryptionUtil.encrypt(occupationAgricultural.Other_Income_per_unit__c);
        // occupationGroupAgriculturalForm.total_income_before_deducting_costs = AesEncryptionUtil.encrypt(occupationAgricultural.Total_Income_Before_Cost_Deduction__c);
        // occupationGroupAgriculturalForm.agricultural_cost = AesEncryptionUtil.encrypt(occupationAgricultural.Cost_of_Seeds_Cuttings_Breeds__c);
        // occupationGroupAgriculturalForm.fertilizer_cost = AesEncryptionUtil.encrypt(occupationAgricultural.Cost_of_LivestockFood_PlantSupplement__c);
        // occupationGroupAgriculturalForm.labor_cost = AesEncryptionUtil.encrypt(occupationAgricultural.Labor_Cost__c);
        // occupationGroupAgriculturalForm.rental_car_rental_fee = AesEncryptionUtil.encrypt(occupationAgricultural.LandRent_CarRent__c);
        // occupationGroupAgriculturalForm.fuel_transportation_costs = AesEncryptionUtil.encrypt(occupationAgricultural.Fuel_Trasporation_Cost__c);
        // occupationGroupAgriculturalForm.other_cost = AesEncryptionUtil.encrypt(occupationAgricultural.Other_Specific_Cost__c);
        // occupationGroupAgriculturalForm.total_cost = AesEncryptionUtil.encrypt(occupationAgricultural.Total_Monthly_Cost__c);
        // occupationGroupAgriculturalForm.monthly_profit = AesEncryptionUtil.encrypt(occupationAgricultural.Net_Profit_per_month__c);
        // occupationGroupAgriculturalForm.farmer_registration = occupationAgricultural.Registration_status_as_farmer__c;
        // occupationGroupAgriculturalForm.name_registration = occupationAgricultural.Name_of_registered_farmer__c;
        // occupationGroupAgriculturalForm.registration_doc_code = occupationAgricultural.Registration_status_as_farm_asset__c;
        // occupationGroupAgriculturalForm.other = occupationAgricultural.Other_Land_use_Details__c;        
        COUpdateCORequestWrapper.OccupationGroupUeReForm occupationGroupUeReForm = new COUpdateCORequestWrapper.OccupationGroupUeReForm();
        occupationGroupUeReForm.career_group_code = occupationUeRe.Career_Group__c;
        occupationGroupUeReForm.main_occupation = occupationUeRe.Occupation_Type__c;
        occupationGroupUeReForm.position = occupationUeRe.Position__c;
        occupationGroupUeReForm.industry = occupationUeRe.Industry__c;
        occupationGroupUeReForm.business_product = occupationUeRe.Business_Product__c;
        occupationGroupUeReForm.job_description = occupationUeRe.Job_Description__c;
        occupationGroupUeReForm.company_name = occupationUeRe.Company_Name__c;
        occupationGroupUeReForm.business_name = occupationUeRe.Company_Name__c;
        // occupationGroupUeReForm.total_income_before_deducting_costs = AesEncryptionUtil.encrypt(occupationUeRe.Total_Income_Before_Cost_Deduction__c);
        // occupationGroupUeReForm.goods_cost = AesEncryptionUtil.encrypt(occupationUeRe.Cost_for_Raw_Materials__c);
        // occupationGroupUeReForm.labor_cost = AesEncryptionUtil.encrypt(occupationUeRe.Labor_Cost__c);
        // occupationGroupUeReForm.rental_car_rental_fee = AesEncryptionUtil.encrypt(occupationUeRe.LandRent_CarRent__c);
        // occupationGroupUeReForm.fuel_transportation_costs = AesEncryptionUtil.encrypt(occupationUeRe.Fuel_Trasporation_Cost__c);
        // occupationGroupUeReForm.other_cost_text = AesEncryptionUtil.encrypt(occupationUeRe.Other_Cost_BusinessOwner__c);
        // occupationGroupUeReForm.other_cost = AesEncryptionUtil.encrypt(occupationUeRe.Other_Specific_Cost__c);
        // occupationGroupUeReForm.total_cost = AesEncryptionUtil.encrypt(occupationUeRe.Total_Monthly_Cost__c);
        // occupationGroupUeReForm.profit = AesEncryptionUtil.encrypt(occupationUeRe.Gross_Profit_After_Cost__c);
        // occupationGroupUeReForm.number_of_products_sold = occupationUeRe.Number_of_product_sold_day__c; 

        occupation.occupation_group_salary_man_form.add(occupationGroupSalaryManForm);
        occupation.occupation_group_agricultural_form.add(occupationGroupAgriculturalForm);
        occupation.occupation_group_ue_re_form.add(occupationGroupUeReForm);

        COUpdateCORequestWrapper.Debt debt = new COUpdateCORequestWrapper.Debt();
        debt.home_Loan = AesEncryptionUtil.encrypt(workOrder.Monthly_Home_Loan_Payment__c + '');
        debt.car_Loan = AesEncryptionUtil.encrypt(workOrder.Monthly_Car_Loan_Payment__c + '');
        debt.credit_card_loans = AesEncryptionUtil.encrypt(workOrder.Monthly_CreditCard_Payment__c + '');
        debt.personal_loans = AesEncryptionUtil.encrypt(workOrder.Monthly_Personal_Loan_payment__c + '');
        debt.motorcycle_loan = AesEncryptionUtil.encrypt(workOrder.Monthly_Motorcycle_Loan_Payment__c + '');
        debt.other_loan_text = AesEncryptionUtil.encrypt(workOrder.Other_Monthly_Loan_Payment__c + '');
        debt.other_loan = AesEncryptionUtil.encrypt(workOrder.Other_Monthly_Loan_Payment_Baht__c + '');
        debt.total_loan = AesEncryptionUtil.encrypt(workOrder.Monthly_NCB_Loans__c + '');  
        COUpdateCORequestWrapper.PersonalExpenses personalExpenses = new COUpdateCORequestWrapper.PersonalExpenses();
        personalExpenses.house_rent = AesEncryptionUtil.encrypt(workOrder.Monthly_Rental_Expense__c + '');
        personalExpenses.parking_fee = AesEncryptionUtil.encrypt(workOrder.Monthly_Carparking_Cost__c + '');
        personalExpenses.other_expenses_text = AesEncryptionUtil.encrypt(workOrder.Other_Personal_Expense__c);
        personalExpenses.other_expenses = AesEncryptionUtil.encrypt(workOrder.Other_Personal_Expense_Baht__c + '');
        personalExpenses.total_personal_expenses = AesEncryptionUtil.encrypt(workOrder.Sum_All_Personal_Expenses__c + '');
        personalExpenses.total_debt_and_expenses = AesEncryptionUtil.encrypt(workOrder.Total_of_NCB_debts_and_personal_expenses__c + '');
        personalExpenses.residual_income = AesEncryptionUtil.encrypt(workOrder.Remaining_Income_After_Expenses_Business__c + '');
        personalExpenses.more_details = workOrder.extra_explanation_occupation_and_income__c;    
        COUpdateCORequestWrapper.ThirdPartyFirst thirdPartyFirst = new COUpdateCORequestWrapper.ThirdPartyFirst();
        thirdPartyFirst.informer = workOrder.Informant_s_name_3rdN1__c;
        thirdPartyFirst.relationship = workOrder.Relationship_with_Purchaser_3rdN1__c == 'อื่นๆ(โปรดระบุ)'? workOrder.Other_relationship_3rdN1__c : workOrder.Relationship_with_Purchaser_3rdN1__c;
        thirdPartyFirst.work_or_live_here = workOrder.Currently_Residing_3rdN1__c;
        thirdPartyFirst.correctness_of_address = workOrder.Address_is_Correct_3rdN1__c;
        thirdPartyFirst.reason_address = workOrder.Reason_CO_3rdN1_Address_is_Correct__c;
        thirdPartyFirst.length_of_residence_original = workOrder.Stay__c;
        thirdPartyFirst.validity_of_length_of_residence = workOrder.Living_since_resident_3rdN1__c;
        thirdPartyFirst.length_of_residence_new = workOrder.Reason_CO_3rdN1_Living_since__c;
        thirdPartyFirst.local_resident_original = '';
        thirdPartyFirst.validity_of_local_resident = workOrder.Local_resident_3rdN1__c;
        thirdPartyFirst.local_resident_new = workOrder.Reason_CO_3rdN1_Local_resident__c;
        thirdPartyFirst.type_of_place_code = workOrder.Resident_type_3rdN1__c;
        thirdPartyFirst.place_condition_code = workOrder.Resident_condition_3rdN1__c;
        thirdPartyFirst.other_info_third_party = workOrder.Additional_information_3rdN1__c;
        thirdPartyFirst.work_or_live_here_new = workOrder.Reason_CO_3rdN1_Currently_Residing__c;
        thirdPartyFirst.longitude_3rdNo1_co = String.valueOf(workOrder.Longitude_3rdN1__c);
        thirdPartyFirst.latitude_3rdNo1_co = String.valueOf(workOrder.Latitude_3rdN1__c);  
        COUpdateCORequestWrapper.ThirdPartySecond thirdPartySecond = new COUpdateCORequestWrapper.ThirdPartySecond();                       
        thirdPartySecond.informer = workOrder.Informant_s_name_3rdN1__c;
        thirdPartySecond.relationship = workOrder.Relationship_with_Purchaser_3rdN2__c == 'อื่นๆ(โปรดระบุ)'? workOrder.Other_relationship_3rdN2__c : workOrder.Relationship_with_Purchaser_3rdN2__c;
        thirdPartySecond.work_or_live_here = workOrder.currently_residing_3rdN2__c;
        thirdPartySecond.correctness_of_address = workOrder.Address_is_Correct_3rdN2__c;
        thirdPartySecond.reason_address = workOrder.Reason_CO_3rdN2_Address_is_Correct__c;
        thirdPartySecond.length_of_residence_original = workOrder.Stay__c;
        thirdPartySecond.validity_of_length_of_residence = workOrder.Living_since_resident_3rdN2__c;
        thirdPartySecond.length_of_residence_new = workOrder.Reason_CO_3rdN2_Living_since__c;
        thirdPartySecond.local_resident_original = '';
        thirdPartySecond.validity_of_local_resident = workOrder.Local_resident_3rdN2__c;
        thirdPartySecond.local_resident_new = workOrder.Reason_CO_3rdN2_Local_resident__c;
        thirdPartySecond.type_of_place_code = workOrder.Resident_type_3rdN2__c;
        thirdPartySecond.place_condition_code = workOrder.Resident_condition_3rdN2__c;
        thirdPartySecond.other_info_third_party = workOrder.Resident_condition_3rdN2__c;
        thirdPartySecond.work_or_live_here_new = workOrder.Reason_CO_3rdN2_currently_residing__c;
        thirdPartySecond.longitude_3rdNo2_co = String.valueOf(workOrder.Longitude_3rdN2__c);
        thirdPartySecond.latitude_3rdNo2_co = String.valueOf(workOrder.Latitude_3rdN2__c);    
        COUpdateCORequestWrapper.CheckerComment checkerComment = new COUpdateCORequestWrapper.CheckerComment();
        checkerComment.result_code = workOrder.Checker_s_evaluation_results__c;
        checkerComment.comment = workOrder.CO_Comment__c;
        checkerComment.income_comment = workOrder.Comment_income_assessment__c;
        checkerComment.doubt_code = workOrder.Doubt_point__c;
        checkerComment.doubt_comment = workOrder.Doubtful_Point_Detail__c;   

        requestWrapper.general = general;
        requestWrapper.vehicle_usage_information = vehicleUsageInformation;
        requestWrapper.investigated_place_information = investigatedPlaceInformation;
        requestWrapper.applicant = requestApplicant;
        requestWrapper.address = requestAddress;
        requestWrapper.occupation = occupation;
        requestWrapper.debt = debt;
        requestWrapper.personal_expenses = personalExpenses;
        requestWrapper.third_party_first = thirdPartyFirst;
        requestWrapper.third_party_second = thirdPartySecond;
        requestWrapper.checker_comment = checkerComment;

        return new List<Output>{updateCO(requestWrapper)};
    }

    // private static final String ENDPOINT_URL = 'callout:MSSGateway/your/api/path'; // ตั้งค่าใน Named Credential หรือ Remote Site

    public static Output updateCO(COUpdateCORequestWrapper requestWrapper) {
        // 1. Get token
        MSSGatewayAccessToken token;
        if (!test.isRunningTest()) {
            token = MSSGatewayAuthService.getAuthToken(TEMP_USER_SESSION_ID);
        } else {
            token = new MSSGatewayAccessToken();
            token.data = new MSSGatewayAccessToken.TokenData(); // สร้าง instance ของ inner class
            token.data.access_token = 'fake-token';
        }
        
        // 2. Serialize request body
        String requestBody = JSON.serialize(requestWrapper);
        requestBody = requestBody.replaceAll('null', '""');
        System.debug(requestBody);

        /** for dry test only [20/08/2025] */
        // StaticResource sr = [SELECT Body FROM StaticResource WHERE Name = 'MSS_Mock_Upload_CO'];
        // String requestBody = sr.Body.toString();  
        // System.debug(requestBody);      

        External_API_Config__mdt config = [SELECT BaseUrl__c, Http_Method__c From External_API_Config__mdt Where DeveloperName = 'MSS_Upload_CO'];

        // 3. Prepare HTTP request
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        // req.setEndpoint(ENDPOINT_URL);
        // req.setMethod('POST');
        req.setEndpoint(config.BaseUrl__c);
        req.setMethod(config.Http_Method__c);        
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Authorization', 'Bearer ' + token.data.access_token);
        req.setBody(requestBody);

        // 4. Send request
        HttpResponse res;
        try {
            res = http.send(req);
        } catch (Exception e) {
            throw new AuraHandledException('HTTP request failed: ' + e.getMessage());
        }

        System.debug(res.getBody());

        Output output = new Output();
        output.endpoint = config.BaseUrl__c;
        output.requestBody = requestBody;
        output.responseBody = res.getBody();
        output.statusCode = String.valueOf(res.getStatusCode());
        // 5. Check response
        // if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
        //     return res.getBody(); // success
        // } else {
        //     throw new AuraHandledException(
        //         'API call failed. Status: ' + res.getStatusCode() + ', Response: ' + res.getBody()
        //     );
        // }
        return output;
    }
}