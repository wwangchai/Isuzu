/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-18-2025
 * @last modified by  : wara.wangchai
**/
global class COCreateWORequestWrapper {
    public AccountWrapper account;
    public AddressWrapper address;
    public ApplicationWrapper application;
    public WorkOrderWrapper wo;

    global class AccountWrapper {
        public String Customer_Ref;
        public String LastName;
        public String FirstName;
        public String Salutation;
        public String Account_Record_Type;
        public String First_Name_Eng;
        public String Last_Name_Eng;
        public String Gender;
        // public Date Date_of_Birth;
        public String Date_of_Birth;
        public String Nickname;
        public String Citizenship;
        public String Nationality;
        public String Marital_Status;
        public String Email;
        public String Mobile_No;
        public String Additional_Phone_1;
        public String Additional_Phone_2;
        public String Additional_Phone_3;
        public String Additional_Phone_4;
        public String Additional_Phone_5;
        public String Additional_Phone_6;
        public String Additional_Phone_7;
        public String Additional_Phone_8;
        public String Additional_Phone_9;
        // public Decimal Down_payment_Amount;
        public String Down_payment_Amount;
        public String MiddleName;
        public String Suffix;
        public String PhotoUrl;
        public String ID_Card_Number;
        public String Middle_Name_Eng;
        public String Source_from;
    }

    global class AddressWrapper {
        public String Resident_Type;
        public String Address_Type;
        public String House_No;
        public String Moo;
        public String Soi;
        public String Tambon;
        public String Amphur_District;
        public String Road;
        public String Province;
        public String Postcode;
        public String Living_Since_Month;
        public String Living_Since_Year;
        public String who_signed;
        public String latitude;
        public String longitude;
    }

    global class ApplicationWrapper {
        public String Lease_Type;
        public String CAP_Application_Number;
        public String ApplicationOwner;
        // public Decimal Down_Payment_Total;
        // public Decimal Down_Payment_Total_Percent;
        // public Decimal Down_Payment_R_T;
        // public Decimal Down_Payment_R_T_Percent;
        // public Decimal Down_Payment_STD;
        // public Decimal Down_Payment_STD_Percent;
        // public Decimal Down_Payment_LP;
        // public Decimal Down_Payment_LP_Percent;
        public String Down_Payment_Total;
        public String Down_Payment_Total_Percent;
        public String Down_Payment_R_T;
        public String Down_Payment_R_T_Percent;
        public String Down_Payment_STD;
        public String Down_Payment_STD_Percent;
        public String Down_Payment_LP;
        public String Down_Payment_LP_Percent;        
        public String Include_LP;
        // public Decimal Down_Payment_CI;
        // public Decimal Down_Payment_CI_Percent;
        public String Down_Payment_CI;
        public String Down_Payment_CI_Percent;        
        public String Include_CI;
        public String Term_Months;
        public String D_Easy_Application_Number;
    }

    global class WorkOrderWrapper {
        public String Model_description;
        // public Decimal Down_Payment_Amount;
        // public Decimal Down_payment_percent;
        // public Decimal Installment_amount;
        public String Down_Payment_Amount;
        public String Down_payment_percent;
        public String Installment_amount;        
        public String Objective_of_HP;
        public String Vehicle_usage_area;
        public String Real_User;
        public String Resident_type_AddressInfo;
        public String Ownership_AddressInfo;
        public String Applicant_Type;
        public String AMLO_Risk;
        public String AMLO_Reason;
        public String longitude;
        public String latitude;
        public String URL_Google_Drive;
        public String mo_rating;
        public String mo_comment;
        //public String customer_photo;
        public String CAP_work_order_id;
        public String Seq_address_no_cap;
        //public String seq_address_no_deasy;
        public String rental_fare;
        public String home_value;
        public String draw_map_file_link;
        public String cancel;
        public String owner_email;
        public String remark_deasy;
        //public String occupation;
        //public String occupation_group;
        // public String occupation_type;
        // public String total_profit;
        public String Customer_Ref;
        public String Job_Description;
        public String Position;
        public String Industry;
        public String Business_Product;
        public List<OccupationWrapper> occupation_type;
    }

    public class OccupationWrapper {
        public String occupation_type;
        public String career_group;
        public String total_profit;
        public String Job_Description;
        public String Position;
        public String Industry;
        public String Business_Product;
        public String Company_Name;
    }
}