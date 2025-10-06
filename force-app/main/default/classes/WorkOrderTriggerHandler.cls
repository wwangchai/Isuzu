/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 10-01-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class WorkOrderTriggerHandler {
    
    public static List<String> errorCollection = new List<String>();

    public static void validateBeforeCompletion(List<WorkOrder> triggerNew, Map<Id, WorkOrder> triggerOldMap) {
        errorCollection.clear(); // always reset before validation

        for (WorkOrder wo : triggerNew) {
            if (wo.Status == 'Completed' && wo.Status != triggerOldMap.get(wo.Id).Status) {
                
                // --- Found Customer ---
                if (wo.Found_Customer__c == null) {
                    String msg = 'Please fill in พบเห็นลูกค้าหรือไม่ before completing the Work Order.';
                    wo.Found_Customer__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Found_Customer__c == 'ไม่พบ' && (wo.Not_found_customer_reason__c == null || wo.Information_Source__c == null)) {
                    String msg = 'When พบเห็นลูกค้าหรือไม่ = "ไม่พบ", the following fields are required: เหตุผลที่ไม่พบลูกค้า, หากไม่พบลูกค้า ได้รับข้อมูลจากใคร?';
                    wo.Found_Customer__c.addError(msg);
                    errorCollection.add(msg);
                }

                // --- CO Results ---
                if (wo.CO_Result_Objective_of_HP__c == null) {
                    String msg = 'Please fill in ผลตรวจ วัตถุประสงค์ในการเช่าซื้อ before completing the Work Order.';
                    wo.CO_Result_Objective_of_HP__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.CO_Result_Vehicle_usage_area__c == null) {
                    String msg = 'Please fill in ผลตรวจ พื้นที่ใช้รถ before completing the Work Order.';
                    wo.CO_Result_Vehicle_usage_area__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.CO_Result_Real_User__c == null) {
                    String msg = 'Please fill in ผลตรวจ ผู้ใช้รถ before completing the Work Order.';
                    wo.CO_Result_Real_User__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Parking_place__c == null) {
                    String msg = 'Please fill in มีสถานที่จอดรถหรือไม่ before completing the Work Order.';
                    wo.Parking_place__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Other_Cars__c == null) {
                    String msg = 'Please fill in ผู้เช่าซื้อมีรถอื่นๆ จอดอยู่ในบ้านกี่คัน before completing the Work Order.';
                    wo.Other_Cars__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Type_of_parking_area__c == null) {
                    String msg = 'Please fill in ประเภทของสถานที่จอดรถ before completing the Work Order.';
                    wo.Type_of_parking_area__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Describe_The_Parking_Location__c == null) {
                    String msg = 'Please fill in บรรยายสถานที่จอดรถ before completing the Work Order.';
                    wo.Describe_The_Parking_Location__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.CO_Result_Objective_of_HP__c == 'No' || wo.CO_Result_Objective_of_HP__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_CarUsage_Objective_of_HP__c == null) {
                    String msg = 'When ผลตรวจ วัตถุประสงค์ในการเช่าซื้อ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล วัตถุประสงค์ในการเช่าซื้อ';
                    wo.CO_Result_Objective_of_HP__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.CO_Result_Vehicle_usage_area__c == 'No' || wo.CO_Result_Vehicle_usage_area__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_CarUsage_Vehicle_usage_area__c == null) {
                    String msg = 'When ผลตรวจ พื้นที่ใช้รถ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล พื้นที่ใช้รถ';
                    wo.CO_Result_Vehicle_usage_area__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.CO_Result_Real_User__c == 'No' || wo.CO_Result_Real_User__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_CarUsage_Real_User__c == null) {
                    String msg = 'When ผลตรวจ ผู้ใช้รถ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ผู้ใช้รถ';
                    wo.CO_Result_Real_User__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Other_Cars__c != '0' && wo.Brand_of_car__c == null) {
                    String msg = 'When ผู้เช่าซื้อมีรถอื่นๆ จอดอยู่ในบ้านกี่คัน = 1 or more, the following fields are required: กรณีที่พบรถยนต์อื่นๆ (ระบุยี่ห้อ)';
                    wo.Other_Cars__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Type_of_parking_area__c == 'ที่จอดรถเช่า' && wo.Parking_area_rent_price__c == null) {
                    String msg = 'When ประเภทของสถานที่จอดรถ = "ที่จอดรถเช่า", the following fields are required: ค่าที่จอดรถ ต่อเดือน (ถ้ามี)';
                    wo.Type_of_parking_area__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Type_of_parking_area__c == 'อื่นๆ' && wo.Type_of_Parking_Area_Other__c == null) {
                    String msg = 'When ประเภทของสถานที่จอดรถ = "อื่นๆ", the following fields are required: ประเภทของสถานที่จอดรถ(อื่นๆ)';
                    wo.Type_of_parking_area__c.addError(msg);
                    errorCollection.add(msg);
                }

                // --- Address Info ---
                if (wo.currently_residing_AddressInfo__c == null) {
                    String msg = 'Please fill in ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ before completing the Work Order.';
                    wo.currently_residing_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Address_is_Correct_AddressInfo__c == null) {
                    String msg = 'Please fill in ที่อยู่ถูกต้องหรือไม่ before completing the Work Order.';
                    wo.Address_is_Correct_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Householder_Correctness_AddressInfo__c == null) {
                    String msg = 'Please fill in ความถูกต้องของกรรมสิทธิ์ before completing the Work Order.';
                    wo.Householder_Correctness_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Living_since_resident_AddressInfo__c == null) {
                    String msg = 'Please fill in ระยะเวลาอยู่อาศัย/ทำงาน/กิจการ before completing the Work Order.';
                    wo.Living_since_resident_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Local_resident_AddressInfo__c == null) {
                    String msg = 'Please fill in เป็นคนในพื้นที่หรือไม่ before completing the Work Order.';
                    wo.Local_resident_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_type_AddressInfo__c == null) {
                    String msg = 'Please fill in ลักษณะของสถานที่ before completing the Work Order.';
                    wo.Resident_type_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Number_of_family_members_AddressInfo__c == null) {
                    String msg = 'Please fill in จำนวนสมาชิกที่อยู่อาศัย/จํานวนพนักงาน before completing the Work Order.';
                    wo.Number_of_family_members_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Landmark_AddressInfo__c == null) {
                    String msg = 'Please fill in สถานที่สำคัญในบริเวณใกล้เคียง/จุดสังเกต before completing the Work Order.';
                    wo.Landmark_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_condition_AddressInfo__c == null) {
                    String msg = 'Please fill in สภาพของสถานที่ before completing the Work Order.';
                    wo.Resident_condition_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Living_with_AddressInfo__c == null) {
                    String msg = 'Please fill in อาศัยอยู่กับใคร before completing the Work Order.';
                    wo.Living_with_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.currently_residing_AddressInfo__c == 'No' || wo.currently_residing_AddressInfo__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_AddressInfo_currently_residing__c == null) {
                    String msg = 'When ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ทำงานหรืออาศัยอยู่ที่นี่หรือไม่';
                    wo.currently_residing_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Address_is_Correct_AddressInfo__c == 'No' || wo.Address_is_Correct_AddressInfo__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_AddressInfo_is_Correct_Address__c == null) {
                    String msg = 'When ที่อยู่ถูกต้องหรือไม่ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ที่อยู่ถูกต้องหรือไม่';
                    wo.Address_is_Correct_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Householder_Correctness_AddressInfo__c == 'No' || wo.Householder_Correctness_AddressInfo__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_AddressInfo_Householder_Correc__c == null) {
                    String msg = 'When ความถูกต้องของกรรมสิทธิ์ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ความถูกต้องของกรรมสิทธิ์';
                    wo.Householder_Correctness_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Living_since_resident_AddressInfo__c == 'No' || wo.Living_since_resident_AddressInfo__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_AddressInfo_Living_since__c == null) {
                    String msg = 'When ระยะเวลาอยู่อาศัย/ทำงาน/กิจการ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ระยะเวลาอาศัย/ทำงาน/กิจการ';
                    wo.Living_since_resident_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Local_resident_AddressInfo__c == 'No' || wo.Local_resident_AddressInfo__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_AddressInfo_Local_resident__c == null) {
                    String msg = 'When เป็นคนในพื้นที่หรือไม่ = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล เป็นคนในพื้นที่หรือไม่';
                    wo.Local_resident_AddressInfo__c.addError(msg);
                    errorCollection.add(msg);
                }

                // --- 3rdN1 ---
                if (wo.Informant_s_name_3rdN1__c == null) {
                    String msg = 'Please fill in ชื่อผู้ให้ข้อมูลของบุคคลที่ 3 คนที่ 1 before completing the Work Order.';
                    wo.Informant_s_name_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Relationship_with_Purchaser_3rdN1__c == null) {
                    String msg = 'Please fill in ความสัมพันธ์ของบุคคลที่ 3 คนที่ 1 before completing the Work Order.';
                    wo.Relationship_with_Purchaser_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Currently_Residing_3rdN1__c == null) {
                    String msg = 'Please fill in ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Currently_Residing_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Address_is_Correct_3rdN1__c == null) {
                    String msg = 'Please fill in ที่อยู่ถูกต้องหรือไม่ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Address_is_Correct_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Living_since_resident_3rdN1__c == null) {
                    String msg = 'Please fill in ระยะเวลาที่อยู่อาศัย/ทำงาน/กิจการ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Living_since_resident_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Local_resident_3rdN1__c == null) {
                    String msg = 'Please fill in เป็นคนในพื้นที่หรือไม่ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Local_resident_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_type_3rdN1__c == null) {
                    String msg = 'Please fill in ลักษณะของสถานที่ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Resident_type_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Additional_information_3rdN1__c == null) {
                    String msg = 'Please fill in ข้อมูลอื่นๆจากบุคคลที่ 3 (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Additional_information_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_condition_3rdN1__c == null) {
                    String msg = 'Please fill in สภาพของสถานที่ (บุคคลที่ 3 คนที่ 1) before completing the Work Order.';
                    wo.Resident_condition_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Currently_Residing_3rdN1__c == 'No' || wo.Currently_Residing_3rdN1__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN1_Currently_Residing__c == null) {
                    String msg = 'When ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ (บุคคลที่ 3 คนที่ 1) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ทำงานหรืออาศัยอยู่ที่นี่ 3rd(1)';
                    wo.Currently_Residing_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Address_is_Correct_3rdN1__c == 'No' || wo.Address_is_Correct_3rdN1__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN1_Address_is_Correct__c == null) {
                    String msg = 'When ที่อยู่ถูกต้องหรือไม่ (บุคคลที่ 3 คนที่ 1) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ที่อยู่ถูกต้องหรือไม่ 3rd(1)';
                    wo.Address_is_Correct_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Living_since_resident_3rdN1__c == 'No' || wo.Living_since_resident_3rdN1__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN1_Living_since__c == null) {
                    String msg = 'When ระยะเวลาที่อยู่อาศัย/ทำงาน/กิจการ (บุคคลที่ 3 คนที่ 1) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ระยะเวลาอาศัย/ทำงาน/กิจการ 3rd(1)';
                    wo.Living_since_resident_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Local_resident_3rdN1__c == 'No' || wo.Local_resident_3rdN1__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN1_Local_resident__c == null) {
                    String msg = 'When เป็นคนในพื้นที่หรือไม่ (บุคคลที่ 3 คนที่ 1) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล เป็นคนในพื้นที่หรือไม่ 3rd(1)';
                    wo.Local_resident_3rdN1__c.addError(msg);
                    errorCollection.add(msg);
                }

                // --- 3rdN2 ---
                if (wo.Informant_s_name_3rdN2__c == null) {
                    String msg = 'Please fill in ชื่อผู้ให้ข้อมูลของบุคคลที่ 3 คนที่ 2 before completing the Work Order.';
                    wo.Informant_s_name_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Relationship_with_Purchaser_3rdN2__c == null) {
                    String msg = 'Please fill in ความสัมพันธ์ของบุคคลที่ 3 คนที่ 2 before completing the Work Order.';
                    wo.Relationship_with_Purchaser_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.currently_residing_3rdN2__c == null) {
                    String msg = 'Please fill in ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.currently_residing_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Address_is_Correct_3rdN2__c == null) {
                    String msg = 'Please fill in ที่อยู่ถูกต้องหรือไม่ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Address_is_Correct_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Living_since_resident_3rdN2__c == null) {
                    String msg = 'Please fill in ระยะเวลาที่อยู่อาศัย/ทำงาน/กิจการ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Living_since_resident_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Local_resident_3rdN2__c == null) {
                    String msg = 'Please fill in เป็นคนในพื้นที่หรือไม่ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Local_resident_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_type_3rdN2__c == null) {
                    String msg = 'Please fill in ลักษณะของสถานที่ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Resident_type_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Additional_information_3rdN2__c == null) {
                    String msg = 'Please fill in ข้อมูลอื่นๆจากบุคคลที่ 3 (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Additional_information_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Resident_condition_3rdN2__c == null) {
                    String msg = 'Please fill in สภาพของสถานที่ (บุคคลที่ 3 คนที่ 2) before completing the Work Order.';
                    wo.Resident_condition_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.currently_residing_3rdN2__c == 'No' || wo.currently_residing_3rdN2__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN2_currently_residing__c == null) {
                    String msg = 'When ทำงานหรืออาศัยอยู่ที่นี่หรือไม่ (บุคคลที่ 3 คนที่ 2) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ทำงานหรืออาศัยอยู่ที่นี่ 3rd(2)';
                    wo.currently_residing_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Address_is_Correct_3rdN2__c == 'No' || wo.Address_is_Correct_3rdN2__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN2_Address_is_Correct__c == null) {
                    String msg = 'When ที่อยู่ถูกต้องหรือไม่ (บุคคลที่ 3 คนที่ 2) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ที่อยู่ถูกต้องหรือไม่ 3rd(2)';
                    wo.Address_is_Correct_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Living_since_resident_3rdN2__c == 'No' || wo.Living_since_resident_3rdN2__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN2_Living_since__c == null) {
                    String msg = 'When ระยะเวลาที่อยู่อาศัย/ทำงาน/กิจการ (บุคคลที่ 3 คนที่ 2) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล ระยะเวลาอาศัย/ทำงาน/กิจการ 3rd(2)';
                    wo.Living_since_resident_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }
                if ((wo.Local_resident_3rdN2__c == 'No' || wo.Local_resident_3rdN2__c == 'ไม่สามารถตรวจสอบได้') && wo.Reason_CO_3rdN2_Local_resident__c == null) {
                    String msg = 'When เป็นคนในพื้นที่หรือไม่ (บุคคลที่ 3 คนที่ 2) = "ไม่ใช่" OR ไม่สามารถตรวจสอบได้, the following fields are required: เหตุผล เป็นคนในพื้นที่หรือไม่ 3rd(2)';
                    wo.Local_resident_3rdN2__c.addError(msg);
                    errorCollection.add(msg);
                }

                // --- Checker & Comments ---
                if (wo.Checker_s_evaluation_results__c == null) {
                    String msg = 'Please fill in ผลการประเมินของ Checker before completing the Work Order.';
                    wo.Checker_s_evaluation_results__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.CO_Comment__c == null) {
                    String msg = 'Please fill in ความเห็นของ CO before completing the Work Order.';
                    wo.CO_Comment__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Comment_income_assessment__c == null) {
                    String msg = 'Please fill in Comment ประเมินรายได้ before completing the Work Order.';
                    wo.Comment_income_assessment__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Doubt_point__c == null) {
                    String msg = 'Please fill in ตรวจพบสิ่งผิดปกติ before completing the Work Order.';
                    wo.Doubt_point__c.addError(msg);
                    errorCollection.add(msg);
                }
                if (wo.Doubt_point__c != 'ไม่พบ' && wo.Doubtful_Point_Detail__c == null) {
                    String msg = 'When ตรวจพบสิ่งผิดปกติ, the following fields are required: สิ่งผิดปกติที่พบ (ถ้ามี)';
                    wo.Doubt_point__c.addError(msg);
                    errorCollection.add(msg);
                }
            }
        }
    }

    /** Temporarily store Salesforce Session Id for using in @future callout to TIL service */
    public static void storeTempUserSessionId(List<WorkOrder> triggerNew) {
        for (WorkOrder wo : triggerNew) {
            wo.USER_SESSION_ID__c = UserInfo.getSessionId();
        }
    }

}