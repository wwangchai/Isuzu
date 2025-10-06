/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-28-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class COWOGetPicklistLabel {

    public class Output {
        @InvocableVariable
        public WOPicklistLabelWrapper woPicklistLabel;
    }

    @InvocableMethod
    public static List<Output> getLabel(List<String> input) {
        WorkOrder wo = [SELECT StatusCategory, Status, ServiceReportLanguage, Priority, DurationType, Business_Product__c, Industry__c, Position__c, Region__c, 
        Registration_status_as_farmer__c, Unit_Production_Volume__c, Type_of_Agriculture__c, Total_Monthly_Income_2__c, Total_Monthly_Income_1__c, 
        Total_Monthly_Income_3__c, Career_Group__c, Occupation_Type__c, Address_is_Correct_3rdN2__c, Local_resident_3rdN2__c, Local_resident_3rdN1__c, 
        Living_since_resident_3rdN1__c, currently_residing_3rdN2__c, Address_is_Correct_3rdN1__c, Living_since_resident_3rdN2__c, Investigate_Place_Type__c, 
        Customer_Type__c, Found_Customer__c, AMLO_Reason__c, AMLO_Risk__c, Checker_s_evaluation_results__c, Doubt_point__c, CO_Recommendation__c, Applicant_Type__c, 
        Resident_Type_App__c, Householder_Correctness_AddressInfo__c, Address_Type__c, Local_resident_NO1__c, Resident_condition_3rdN1__c, Resident_type_3rdN1__c, 
        Resident_condition_work__c, Local_resident_work__c, Resident_type_3rdN2__c, Local_resident_NO2__c, Resident_condition_3rdN2__c, 
        Relationship_with_Purchaser_3rdN2__c, Living_since_resident_AddressInfo__c, Working_place_type__c, Working_experience__c, Living_with_AddressInfo__c, 
        Ownership_AddressInfo__c, Resident_condition_AddressInfo__c, Resident_type_AddressInfo__c, Local_resident_AddressInfo__c, Living_Since_No1__c, 
        currently_residing_AddressInfo__c, Address_is_Correct_AddressInfo__c, Currently_Residing_3rdN1__c, Relationship_with_Purchaser_3rdN1__c, 
        Type_of_parking_area__c, Other_Cars__c, Parking_place__c, CO_Result_Vehicle_usage_area__c, CO_Result_Objective_of_HP__c, Inv_result_model_description__c, 
        Objective_of_HP__c, Inv_result_installment_amount__c, CO_Result_Real_User__c, Inv_result_down_payment_percent__c, Inv_result_down_payment_amount__c 
        From WorkOrder WHERE Id = :input[0] LIMIT 1];
        WOPicklistLabelWrapper woPicklistLabel = new WOPicklistLabelWrapper();
        woPicklistLabel.StatusCategory = PicklistUtil.getPicklistLabel('WorkOrder', 'StatusCategory', wo.StatusCategory);
        woPicklistLabel.Status = PicklistUtil.getPicklistLabel('WorkOrder', 'Status', wo.Status);
        woPicklistLabel.ServiceReportLanguage = PicklistUtil.getPicklistLabel('WorkOrder', 'ServiceReportLanguage', wo.ServiceReportLanguage);
        woPicklistLabel.Priority = PicklistUtil.getPicklistLabel('WorkOrder', 'Priority', wo.Priority);
        woPicklistLabel.DurationType = PicklistUtil.getPicklistLabel('WorkOrder', 'DurationType', wo.DurationType);
        woPicklistLabel.Business_Product = PicklistUtil.getPicklistLabel('WorkOrder', 'Business_Product__c', wo.Business_Product__c);
        woPicklistLabel.Industry = PicklistUtil.getPicklistLabel('WorkOrder', 'Industry__c', wo.Industry__c);
        woPicklistLabel.Position = PicklistUtil.getPicklistLabel('WorkOrder', 'Position__c', wo.Position__c);
        woPicklistLabel.Region = PicklistUtil.getPicklistLabel('WorkOrder', 'Region__c', wo.Region__c);
        woPicklistLabel.Registration_status_as_farmer = PicklistUtil.getPicklistLabel('WorkOrder', 'Registration_status_as_farmer__c', wo.Registration_status_as_farmer__c);
        woPicklistLabel.Unit_Production_Volume = PicklistUtil.getPicklistLabel('WorkOrder', 'Unit_Production_Volume__c', wo.Unit_Production_Volume__c);
        woPicklistLabel.Type_of_Agriculture = PicklistUtil.getPicklistLabel('WorkOrder', 'Type_of_Agriculture__c', wo.Type_of_Agriculture__c);
        woPicklistLabel.Total_Monthly_Income_2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Total_Monthly_Income_2__c', wo.Total_Monthly_Income_2__c);
        woPicklistLabel.Total_Monthly_Income_1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Total_Monthly_Income_1__c', wo.Total_Monthly_Income_1__c);
        woPicklistLabel.Total_Monthly_Income_3 = PicklistUtil.getPicklistLabel('WorkOrder', 'Total_Monthly_Income_3__c', wo.Total_Monthly_Income_3__c);
        woPicklistLabel.Career_Group = PicklistUtil.getPicklistLabel('WorkOrder', 'Career_Group__c', wo.Career_Group__c);
        woPicklistLabel.Occupation_Type = PicklistUtil.getPicklistLabel('WorkOrder', 'Occupation_Type__c', wo.Occupation_Type__c);
        woPicklistLabel.Address_is_Correct_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Address_is_Correct_3rdN2__c', wo.Address_is_Correct_3rdN2__c);
        woPicklistLabel.Local_resident_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_3rdN2__c', wo.Local_resident_3rdN2__c);
        woPicklistLabel.Local_resident_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_3rdN1__c', wo.Local_resident_3rdN1__c);
        woPicklistLabel.Living_since_resident_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Living_since_resident_3rdN1__c', wo.Living_since_resident_3rdN1__c);
        woPicklistLabel.currently_residing_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'currently_residing_3rdN2__c', wo.currently_residing_3rdN2__c);
        woPicklistLabel.Address_is_Correct_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Address_is_Correct_3rdN1__c', wo.Address_is_Correct_3rdN1__c);
        woPicklistLabel.Living_since_resident_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Living_since_resident_3rdN2__c', wo.Living_since_resident_3rdN2__c);
        woPicklistLabel.Investigate_Place_Type = PicklistUtil.getPicklistLabel('WorkOrder', 'Investigate_Place_Type__c', wo.Investigate_Place_Type__c);
        woPicklistLabel.Customer_Type = PicklistUtil.getPicklistLabel('WorkOrder', 'Customer_Type__c', wo.Customer_Type__c);
        woPicklistLabel.Found_Customer = PicklistUtil.getPicklistLabel('WorkOrder', 'Found_Customer__c', wo.Found_Customer__c);
        woPicklistLabel.AMLO_Reason = PicklistUtil.getPicklistLabel('WorkOrder', 'AMLO_Reason__c', wo.AMLO_Reason__c);
        woPicklistLabel.AMLO_Risk = PicklistUtil.getPicklistLabel('WorkOrder', 'AMLO_Risk__c', wo.AMLO_Risk__c);
        woPicklistLabel.Checker_s_evaluation_results = PicklistUtil.getPicklistLabel('WorkOrder', 'Checker_s_evaluation_results__c', wo.Checker_s_evaluation_results__c);
        woPicklistLabel.Doubt_point = PicklistUtil.getPicklistLabel('WorkOrder', 'Doubt_point__c', wo.Doubt_point__c);
        woPicklistLabel.CO_Recommendation = PicklistUtil.getPicklistLabel('WorkOrder', 'CO_Recommendation__c', wo.CO_Recommendation__c);
        woPicklistLabel.Applicant_Type = PicklistUtil.getPicklistLabel('WorkOrder', 'Applicant_Type__c', wo.Applicant_Type__c);
        woPicklistLabel.Resident_Type_App = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_Type_App__c', wo.Resident_Type_App__c);
        woPicklistLabel.Householder_Correctness_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Householder_Correctness_AddressInfo__c', wo.Householder_Correctness_AddressInfo__c);
        woPicklistLabel.Address_Type = PicklistUtil.getPicklistLabel('WorkOrder', 'Address_Type__c', wo.Address_Type__c);
        woPicklistLabel.Local_resident_NO1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_NO1__c', wo.Local_resident_NO1__c);
        woPicklistLabel.Resident_condition_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_condition_3rdN1__c', wo.Resident_condition_3rdN1__c);
        woPicklistLabel.Resident_type_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_type_3rdN1__c', wo.Resident_type_3rdN1__c);
        woPicklistLabel.Resident_condition_work = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_condition_work__c', wo.Resident_condition_work__c);
        woPicklistLabel.Local_resident_work = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_work__c', wo.Local_resident_work__c);
        woPicklistLabel.Resident_type_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_type_3rdN2__c', wo.Resident_type_3rdN2__c);
        woPicklistLabel.Local_resident_NO2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_NO2__c', wo.Local_resident_NO2__c);
        woPicklistLabel.Resident_condition_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_condition_3rdN2__c', wo.Resident_condition_3rdN2__c);
        woPicklistLabel.Relationship_with_Purchaser_3rdN2 = PicklistUtil.getPicklistLabel('WorkOrder', 'Relationship_with_Purchaser_3rdN2__c', wo.Relationship_with_Purchaser_3rdN2__c);
        woPicklistLabel.Living_since_resident_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Living_since_resident_AddressInfo__c', wo.Living_since_resident_AddressInfo__c);
        woPicklistLabel.Working_place_type = PicklistUtil.getPicklistLabel('WorkOrder', 'Working_place_type__c', wo.Working_place_type__c);
        woPicklistLabel.Working_experience = PicklistUtil.getPicklistLabel('WorkOrder', 'Working_experience__c', wo.Working_experience__c);
        woPicklistLabel.Living_with_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Living_with_AddressInfo__c', wo.Living_with_AddressInfo__c);
        woPicklistLabel.Ownership_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Ownership_AddressInfo__c', wo.Ownership_AddressInfo__c);
        woPicklistLabel.Resident_condition_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_condition_AddressInfo__c', wo.Resident_condition_AddressInfo__c);
        woPicklistLabel.Resident_type_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Resident_type_AddressInfo__c', wo.Resident_type_AddressInfo__c);
        woPicklistLabel.Local_resident_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Local_resident_AddressInfo__c', wo.Local_resident_AddressInfo__c);
        woPicklistLabel.Living_Since_No1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Living_Since_No1__c', wo.Living_Since_No1__c);
        woPicklistLabel.currently_residing_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'currently_residing_AddressInfo__c', wo.currently_residing_AddressInfo__c);
        woPicklistLabel.Address_is_Correct_AddressInfo = PicklistUtil.getPicklistLabel('WorkOrder', 'Address_is_Correct_AddressInfo__c', wo.Address_is_Correct_AddressInfo__c);
        woPicklistLabel.Currently_Residing_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Currently_Residing_3rdN1__c', wo.Currently_Residing_3rdN1__c);
        woPicklistLabel.Relationship_with_Purchaser_3rdN1 = PicklistUtil.getPicklistLabel('WorkOrder', 'Relationship_with_Purchaser_3rdN1__c', wo.Relationship_with_Purchaser_3rdN1__c);
        woPicklistLabel.Type_of_parking_area = PicklistUtil.getPicklistLabel('WorkOrder', 'Type_of_parking_area__c', wo.Type_of_parking_area__c);
        woPicklistLabel.Other_Cars = PicklistUtil.getPicklistLabel('WorkOrder', 'Other_Cars__c', wo.Other_Cars__c);
        woPicklistLabel.Parking_place = PicklistUtil.getPicklistLabel('WorkOrder', 'Parking_place__c', wo.Parking_place__c);
        woPicklistLabel.CO_Result_Vehicle_usage_area = PicklistUtil.getPicklistLabel('WorkOrder', 'CO_Result_Vehicle_usage_area__c', wo.CO_Result_Vehicle_usage_area__c);
        woPicklistLabel.CO_Result_Objective_of_HP = PicklistUtil.getPicklistLabel('WorkOrder', 'CO_Result_Objective_of_HP__c', wo.CO_Result_Objective_of_HP__c);
        woPicklistLabel.Inv_result_model_description = PicklistUtil.getPicklistLabel('WorkOrder', 'Inv_result_model_description__c', wo.Inv_result_model_description__c);
        woPicklistLabel.Objective_of_HP = PicklistUtil.getPicklistLabel('WorkOrder', 'Objective_of_HP__c', wo.Objective_of_HP__c);
        woPicklistLabel.Inv_result_installment_amount = PicklistUtil.getPicklistLabel('WorkOrder', 'Inv_result_installment_amount__c', wo.Inv_result_installment_amount__c);
        woPicklistLabel.CO_Result_Real_User = PicklistUtil.getPicklistLabel('WorkOrder', 'CO_Result_Real_User__c', wo.CO_Result_Real_User__c);
        woPicklistLabel.Inv_result_down_payment_percent = PicklistUtil.getPicklistLabel('WorkOrder', 'Inv_result_down_payment_percent__c', wo.Inv_result_down_payment_percent__c);
        woPicklistLabel.Inv_result_down_payment_amount = PicklistUtil.getPicklistLabel('WorkOrder', 'Inv_result_down_payment_amount__c', wo.Inv_result_down_payment_amount__c);
        Output output = new Output();
        output.woPicklistLabel = woPicklistLabel;
        return new List<Output>{output};
    }

}