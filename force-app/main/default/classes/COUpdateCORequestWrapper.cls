/**
 * @description       : edit encrypted field
 * @author            : wara.wangchai
 * @last modified on  : 09-22-2025
 * @last modified by  : wara.wangchai
**/
public class COUpdateCORequestWrapper {

    public String cap_application_no;
    public String mss_application_no;
    public String fa_owner;
    public String amlo_risk;
    public String amlo_risk_reason;
    public Integer submit_status;
    public String submit_date;
    public String wo_url;
    public String mss_co_user_name;
    public String mss_work_order_number;

    public General general;
    public VehicleUsageInformation vehicle_usage_information;
    public InvestigatedPlaceInformation investigated_place_information;
    public Applicant applicant;
    public Address address;
    public Occupation occupation;
    public Debt debt;
    public PersonalExpenses personal_expenses;
    public ThirdPartyFirst third_party_first;
    public ThirdPartySecond third_party_second;
    public CheckerComment checker_comment;

    // ---------------- INNER CLASSES ----------------

    public class General {
        public String customer_photo;
        public Boolean found_customer;
        public String found_customer_reason;
        public String url_google_drive;
        public String investigate_place;
        public String mobile_number;
        public String additional_phone_1;
        public String additional_phone_2;
        public String model_description;
        public String down_payment_amount;
        public String down_payment_percent;
        public String installment_amount;
    }

    public class VehicleUsageInformation {
        public String objective_of_hp_original;
        public String validity_of_objective_of_hp;
        public String objective_of_hp_new;
        public String vehicle_usage_area_original;
        public String validity_of_vehicle_usage_area;
        public String vehicle_usage_area_new;
        public String parking_place;
        public String real_user_original;
        public String validity_of_real_user;
        public String real_user_new;
        public String how_many_other_cars;
        public String other_cars_brand;
        public String types_of_parking_spaces;
        public String specify_parking_place;
        public Double parking_rental_fee;
        public String describe_parking_location;
    }

    public class InvestigatedPlaceInformation {
        public String validity_of_work_or_live_here;
        public String work_or_live_here_new;
        public String correctness_of_address;
        public String incorrect_address_reason;
        public String correctness_of_ownership_original;
        public String correctness_of_ownership_new;
        public String correctness_of_ownership;
        public String length_of_residence_original;
        public String validity_of_length_of_residence;
        public String length_of_residence_new;
        public String local_resident_original;
        public String validity_of_local_resident;
        public String local_resident_new;
        public String type_of_place_code;
        public String place_condition_code;
        public String live_with;
        public String landmark;
        public Integer number_of_family_member;
    }

    public class Applicant {
        public String xdeasy_customer_ref;
        public String customer_id;
        public String customer_type;
        public String marital_status_code;
        public String thai_title_code;
        public String customer_name_th;
        public String customer_last_name_th;
        public String customer_nickname_th;
        public String eng_title_code;
        public String customer_name_en;
        public String customer_last_name_en;
        public String customer_nickname_en;
        public String applicant_type;
        public String customer_photo;
        public String email;
        public String fa_name;
    }

    public class Address {
        public String address_id;
        public String address_type;
        public Integer seq_no;
        public String house_no;
        public String building;
        public String moo;
        public String village;
        public String soi;
        public String street;
        public String tambon_sub_district_code;
        public String amphur_district_code;
        public String province_code;
        public String country_code;
        public String post_code;
        public String rental_fare;
        public String home_value;
        public String living_since_year;
        public String living_since_month;
        public Integer time_in_year;
        public Integer time_in_month;
        public String draw_map_file;
        public String longitude;
        public String latitude;
    }

    public class Occupation {
        public List<OccupationGroupSalaryManForm> occupation_group_salary_man_form;
        public List<OccupationGroupAgriculturalForm> occupation_group_agricultural_form;
        public List<OccupationGroupUeReForm> occupation_group_ue_re_form;
    }

    public class OccupationGroupSalaryManForm {
        public String career_group_code;
        public String main_occupation;
        public String position;
        public String industry;
        public String business_product;
        public String job_description;
        public String company_name;
        public String salary_of_main_occupation_1st_month;
        public String salary_of_main_occupation_2nd_month;
        public String salary_of_main_occupation_3rd_month;
        public String average_bonus_per_month;
        public String average_salary_per_month;
    }

    public class OccupationGroupAgriculturalForm {
        public String career_group_code;
        public String main_occupation;
        public String position;
        public String industry;
        public String business_product;
        public String job_description;
        public String company_name;
        public String product_place;
        public String harvesting_time_per_year;
        public String number_of_types_of_agricultural_products;
        public String selling_price;
        public String other_price;
        public String total_income_before_deducting_costs;
        public String agricultural_cost;
        public String fertilizer_cost;
        public String labor_cost;
        public String rental_car_rental_fee;
        public String fuel_transportation_costs;
        public String other_cost;
        public String total_cost;
        public String monthly_profit;
        public Boolean farmer_registration;
        public String name_registration;
        public String registration_doc_code;
        public String other;
    }

    public class OccupationGroupUeReForm {
        public String career_group_code;
        public String main_occupation;
        public String position;
        public String industry;
        public String business_product;
        public String job_description;
        public String company_name;
        public String occupation_type;
        public String business_name;
        public String total_income_before_deducting_costs;
        public String goods_cost;
        public String labor_cost;
        public String rental_car_rental_fee;
        public String fuel_transportation_costs;
        public String other_cost_text;
        public String other_cost;
        public String total_cost;
        public String profit;
        public String number_of_products_sold;
    }

    public class Debt {
        public String home_loan;
        public String car_loan;
        public String credit_card_loans;
        public String personal_loans;
        public String motorcycle_loan;
        public String other_loan_text;
        public String other_loan;
        public String total_loan;
    }

    public class PersonalExpenses {
        public String house_rent;
        public String parking_fee;
        public String other_expenses_text;
        public String other_expenses;
        public String total_personal_expenses;
        public String total_debt_and_expenses;
        public String residual_income;
        public String more_details;
    }

    public class ThirdPartyFirst {
        public String informer;
        public String relationship;
        public String work_or_live_here;
        public String correctness_of_address;
        public String reason_address;
        public String length_of_residence_original;
        public String validity_of_length_of_residence;
        public String length_of_residence_new;
        public String local_resident_original;
        public String validity_of_local_resident;
        public String local_resident_new;
        public String type_of_place_code;
        public String place_condition_code;
        public String other_info_third_party;
        public String work_or_live_here_new;
        public String longitude_3rdNo1_co;
        public String latitude_3rdNo1_co;
    }

    public class ThirdPartySecond {
        public String informer;
        public String relationship;
        public String work_or_live_here;
        public String correctness_of_address;
        public String reason_address;
        public String length_of_residence_original;
        public String validity_of_length_of_residence;
        public String length_of_residence_new;
        public String local_resident_original;
        public String validity_of_local_resident;
        public String local_resident_new;
        public String type_of_place_code;
        public String place_condition_code;
        public String other_info_third_party;
        public String work_or_live_here_new;
        public String longitude_3rdNo2_co;
        public String latitude_3rdNo2_co;
    }

    public class CheckerComment {
        public String result_code;
        public String comment;
        public String income_comment;
        public String doubt_code;
        public String doubt_comment;
    }

    // public String cap_application_no;
    // public String mss_application_no;
    // public String fa_owner;
    // public String amlo_risk;
    // public String amlo_risk_reason;
    // public Integer submit_status;
    // public String customer_photo;

    // public General general;
    // public VehicleUsageInformation vehicle_usage_information;
    // public InvestigatedPlaceInformation investigated_place_information;
    // public Applicant applicant;

    // public Address address;
    // public Occupation occupation;
    // public Debt debt;
    // public PersonalExpenses personal_expenses;
    // public ThirdPartyFirst third_party_first;
    // public ThirdPartySecond third_party_second;
    // public CheckerComment checker_comment;

    // public String more_details;
    // public String co_comment;
    // public String mss_co_user_name;
    // public String mss_work_order_number;

    // // ---------------- INNER CLASSES ----------------

    // public class General {
    //     public Boolean found_customer;
    //     public String found_customer_reason;
    //     public String url_google_drive;
    //     public String investigate_place;
    //     public String mobile_number;
    //     public String model_description;
    //     public String down_payment_amount; 
    //     public String down_payment_percent;
    //     public String installment_amount;
    // }

    // public class VehicleUsageInformation {
    //     public String objective_of_hp_original;
    //     public String validity_of_objective_of_hp;
    //     public String objective_of_hp_new;
    //     public String vehicle_usage_area_original;
    //     public String validity_of_vehicle_usage_area;
    //     public String vehicle_usage_area_new;
    //     public String parking_place;
    //     public String real_user_original;
    //     public String validity_of_real_user;
    //     public String real_user_new;
    //     public String how_many_other_cars;
    //     public String other_cars_brand;
    //     public String types_of_parking_spaces;
    //     public String specify_parking_place;
    //     public String parking_rental_fee;
    // }

    // public class InvestigatedPlaceInformation {
    //     public String validity_of_work_or_live_here;
    //     public String work_or_live_here_new;
    //     public String correctness_of_address;
    //     public String correctness_of_ownership_original;
    //     public String correctness_of_ownership_new;
    //     public String correctness_of_ownership;
    //     public String length_of_residence_original;
    //     public String validity_of_length_of_residence;
    //     public String length_of_residence_new;
    //     public String local_resident_original;
    //     public String validity_of_local_resident;
    //     public String local_resident_new;
    //     public String type_of_place_code;
    //     public String place_condition_code;
    //     public String live_with;
    //     public String landmark;
    //     public Integer number_of_family_member;
    // }

    // public class Applicant {
    //     public String xdeasy_customer_ref;
    //     public String customer_id;
    //     public String customer_type;
    //     public String marital_status_code;
    //     public String thai_title_code;
    //     public String customer_name_th;
    //     public String customer_last_name_th;
    //     public String customer_nickname_th;
    //     public String eng_title_code;
    //     public String customer_name_en;
    //     public String customer_last_name_en;
    //     public String customer_nickname_en;
    //     public String applicant_type;
    //     public String customer_photo;
    //     public String email;
    //     public String fa_name;
    //     public String real_user_new;
    //     public String how_many_other_cars;
    //     public String other_cars_brand;
    //     public String types_of_parking_spaces;
    //     public String specify_parking_place;
    //     public String parking_rental_fee;
    // }

    // public class Address {
    //     public Integer address_id;
    //     public String address_type;
    //     public Integer seq_no;
    //     public String property_type_code;
    //     public String residence_type_code;
    //     public String house_no;
    //     public String building;
    //     public String moo;
    //     public String village;
    //     public String soi;
    //     public String street;
    //     public String tambon_sub_district_code;
    //     public String amphur_district_code;
    //     public String province_code;
    //     public String country_code;
    //     public String post_code;
    //     public String rental_fare;
    //     public String home_value;
    //     public String living_since_year;
    //     public String living_since_month;
    //     public Integer time_in_year;
    //     public Integer time_in_month;
    //     public String draw_map_file;
    //     public String longitude;
    //     public String latitude;
    // }

    // public class Occupation {
    //     public List<OccupationGroupSalaryManForm> occupation_group_salary_man_form;
    //     public List<OccupationGroupAgriculturalForm> occupation_group_agricultural_form;
    //     public List<OccupationGroupUeReForm> occupation_group_ue_re_form;
    // }

    // public class OccupationGroupSalaryManForm {
    //     public String career_group_code;
    //     public Boolean main_occupation;
    //     public String salary_of_main_occupation_1st_month;
    //     public String salary_of_main_occupation_2nd_month;
    //     public String salary_of_main_occupation_3rd_month;
    //     public String average_bonus_per_month;
    //     public String average_salary_per_month;
    // }

    // // --- Agricultural ---
    // public class OccupationGroupAgriculturalForm {
    //     public String career_group_code;
    //     public Boolean main_occupation;
    //     public String product_type_code;
    //     public String producr_place;
    //     public Integer harvesting_time_per_year;
    //     public Integer number_of_types_of_agricultural_products;
    //     public String selling_price;
    //     public String other_price;
    //     public String total_income_before_deducting_costs;
    //     public String agricultural_cost;
    //     public String fertilizer_cost;
    //     public String labor_cost;
    //     public String rental_car_rental_fee;
    //     public String fuel_transportation_costs;
    //     public String other_cost;
    //     public String total_cost;
    //     public String monthly_profit;
    //     public String farmer_registration;
    //     public String name_registration;
    //     public String registration_doc_code;
    //     public String other;
    // }
    // // --- UE/RE (ธุรกิจ / ค้าขาย / รับจ้าง) ---
    // public class OccupationGroupUeReForm {
    //     public String career_group_code;
    //     public Boolean main_occupation;
    //     public String occupation_type;
    //     public String business_name;
    //     public String total_income_before_deducting_costs;
    //     public String goods_cost;
    //     public String labor_cost;
    //     public String rental_car_rental_fee;
    //     public String fuel_transportation_costs;
    //     public String other_cost_text;
    //     public String other_cost;
    //     public String total_cost;
    //     public String profit;
    //     public Integer number_of_products_sold;
    // }

    // public class Debt {
    //     public String home_Loan;
    //     public String car_Loan;
    //     public String credit_card_loans;
    //     public String personal_loans;
    //     public String motorcycle_loan;
    //     public String other_loan_text;
    //     public String other_loan;
    //     public String total_loan;
    // }

    // public class PersonalExpenses {
    //     public String house_rent;
    //     public String parking_fee;
    //     public String other_expenses_text;
    //     public String other_expenses;
    //     public String total_personal_expenses;
    //     public String total_debt_and_expenses;
    //     public String residual_income;
    // }

    // public class ThirdPartyFirst {
    //     public String informer;
    //     public String relationship;
    //     public String work_or_live_here;
    //     public String correctness_of_address;
    //     public String reason_address;
    //     public String length_of_residence_original;
    //     public String validity_of_length_of_residence;
    //     public String length_of_residence_new;
    //     public String local_resident_original;
    //     public String validity_of_local_resident;
    //     public String local_resident_new;
    //     public String type_of_place_code;
    //     public String place_condition_code;
    //     public String other_info_third_party;
    // }

    // public class ThirdPartySecond {
    //     public String informer;
    //     public String relationship;
    //     public String work_or_live_here;
    //     public String correctness_of_address;
    //     public String reason_address;
    //     public String length_of_residence_original;
    //     public String validity_of_length_of_residence;
    //     public String length_of_residence_new;
    //     public String local_resident_original;
    //     public String validity_of_local_resident;
    //     public String local_resident_new;
    //     public String type_of_place_code;
    //     public String place_condition_code;
    //     public String other_info_third_party;
    // }

    // public class CheckerComment {
    //     public String result_code;
    //     public String comment;
    //     public String income_comment;
    //     public String doubt_code;
    //     public String doubt_comment;
    // }
}