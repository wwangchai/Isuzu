@IsTest
public class COUpdateCORequestWrapperTest {
    
    @IsTest
    static void testDeserializeCOUpdateCORequestWrapper() {
        // JSON ตัวอย่าง (mock)
        String jsonInput = '{' +
            '"cap_application_no":"CAP-001",' +
            '"mss_application_no":"MSS-001",' +
            '"fa_owner":"John Doe",' +
            '"amlo_risk":"HIGH",' +
            '"amlo_risk_reason":"Blacklist",' +
            '"submit_status":1,' +
            '"customer_photo":"photoURL",' +

            '"general":{"found_customer":true,"found_customer_reason":"Verified","url_google_drive":"http://drive","investigate_place":"Office"},' +

            '"vehicle_usage_information":{"objective_of_hp_original":"Travel","validity_of_objective_of_hp":"Valid","objective_of_hp_new":"Work"},' +

            '"investigated_place_information":{"validity_of_work_or_live_here":"Yes","work_or_live_here_new":"Bangkok","correctness_of_address":"Correct"},' +

            '"applicant":{"xdeasy_customer_ref":"X001","customer_id":"C001","customer_type":"Individual","customer_name_th":"สมชาย","customer_last_name_th":"ใจดี"},' +

            '"address":{"address_id":101,"address_type":"HOME","house_no":"99/1","province_code":"10"},' +

            '"occupation":{"occupation_group_salary_man_form":[{"career_group_code":"OFFICE","main_occupation":true,"salary_of_main_occupation_1st_month":"10000"}],' +
            '"occupation_group_agricultural_form":[{"career_group_code":"AG01","main_occupation":true,"product_type_code":"RICE","producr_place":"Farm1","harvesting_time_per_year":2,"monthly_profit":"5000"}],' +
            '"occupation_group_ue_re_form":[{"career_group_code":"UE01","main_occupation":true,"occupation_type":"Retail","business_name":"Shop A","profit":"7000"}]' +
            '},' +

            '"debt":{"home_Loan":"100000","car_Loan":"200000","credit_card_loans":"50000"},' +

            '"personal_expenses":{"house_rent":"7000","parking_fee":"2000","residual_income":"30000"},' +

            '"third_party_first":{"informer":"Neighbor","relationship":"Friend"},' +
            '"third_party_second":{"informer":"Colleague","relationship":"Workmate"},' +

            '"checker_comment":{"result_code":"PASS","comment":"Looks good"},' +

            '"more_details":"Extra info",' +
            '"co_comment":"Internal note",' +
            '"mss_co_user_name":"testerUser",' +
            '"mss_work_order_number":"WO-999"' +
        '}';

        // Deserialize
        COUpdateCORequestWrapper wrap = (COUpdateCORequestWrapper) JSON.deserialize(jsonInput, COUpdateCORequestWrapper.class);

        // ตรวจข้อมูลหลัก
        System.assertEquals('CAP-001', wrap.cap_application_no);
        System.assertEquals('MSS-001', wrap.mss_application_no);
        System.assertEquals('John Doe', wrap.fa_owner);
        System.assertEquals('HIGH', wrap.amlo_risk);
        System.assertEquals(1, wrap.submit_status);

        // ตรวจ General
        System.assertEquals(true, wrap.general.found_customer);
        System.assertEquals('Verified', wrap.general.found_customer_reason);

        // ตรวจ Applicant
        System.assertEquals('C001', wrap.applicant.customer_id);
        System.assertEquals('สมชาย', wrap.applicant.customer_name_th);

        // ตรวจ Address
        System.assertEquals(101, wrap.address.address_id);
        System.assertEquals('HOME', wrap.address.address_type);
        System.assertEquals('10', wrap.address.province_code);

        // ตรวจ Occupation (SalaryMan)
        System.assertEquals('OFFICE', wrap.occupation.occupation_group_salary_man_form[0].career_group_code);
        System.assertEquals(true, wrap.occupation.occupation_group_salary_man_form[0].main_occupation);

        // ตรวจ Occupation (Agricultural)
        System.assertEquals('AG01', wrap.occupation.occupation_group_agricultural_form[0].career_group_code);
        System.assertEquals('5000', wrap.occupation.occupation_group_agricultural_form[0].monthly_profit);

        // ตรวจ Occupation (UE/RE)
        System.assertEquals('UE01', wrap.occupation.occupation_group_ue_re_form[0].career_group_code);
        System.assertEquals('Shop A', wrap.occupation.occupation_group_ue_re_form[0].business_name);

        // ตรวจ Debt
        System.assertEquals('100000', wrap.debt.home_Loan);
        System.assertEquals('200000', wrap.debt.car_Loan);

        // ตรวจ PersonalExpenses
        System.assertEquals('7000', wrap.personal_expenses.house_rent);
        System.assertEquals('30000', wrap.personal_expenses.residual_income);

        // ตรวจ ThirdParty
        System.assertEquals('Neighbor', wrap.third_party_first.informer);
        System.assertEquals('Colleague', wrap.third_party_second.informer);

        // ตรวจ CheckerComment
        System.assertEquals('PASS', wrap.checker_comment.result_code);
        System.assertEquals('Looks good', wrap.checker_comment.comment);

        // ตรวจอื่น ๆ
        System.assertEquals('Extra info', wrap.more_details);
        System.assertEquals('testerUser', wrap.mss_co_user_name);
        System.assertEquals('WO-999', wrap.mss_work_order_number);
    }
}