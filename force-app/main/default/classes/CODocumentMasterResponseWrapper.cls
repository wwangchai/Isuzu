/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-28-2025
 * @last modified by  : wara.wangchai
**/
global class CODocumentMasterResponseWrapper {
    @AuraEnabled public String status_code;
    @AuraEnabled public String message_status;
    @AuraEnabled public DataWrapper data;

    public class DataWrapper {
        @AuraEnabled public List<CategoryWrapper> category;
        @AuraEnabled public List<AssociateWrapper> associate;
    }

    public class CategoryWrapper {
        @AuraEnabled public String category_code;
        @AuraEnabled public String category_name;
        @AuraEnabled public String category_role;
        @AuraEnabled public String status;
        @AuraEnabled public List<SubcategoryWrapper> subcategory;
    }

    public class SubcategoryWrapper {
        @AuraEnabled public String subcategory_code;
        @AuraEnabled public String subcategory_type;
        @AuraEnabled public String subcategory_doc_name;
        @AuraEnabled public String mapping_field;
        @AuraEnabled public String mapping_value;
        @AuraEnabled public Boolean required;
        @AuraEnabled public String required_for_role;
        @AuraEnabled public String prefix;
        @AuraEnabled public List<SubcategoryDocWrapper> subcategory;  // ใช้ซ้ำชื่อ key เดิมในโครงสร้างซ้อน
    }

    public class SubcategoryDocWrapper {
        @AuraEnabled public String subcategory_doc_code;
        @AuraEnabled public String subcategory_doc_name;
        @AuraEnabled public Boolean required;
        @AuraEnabled public String prefix;
    }

    public class AssociateWrapper {
        @AuraEnabled public String associate_code;
        @AuraEnabled public String lease_type;
        @AuraEnabled public String applicant_type;
        @AuraEnabled public String customer_type;
        @AuraEnabled public String revision_no;
        @AuraEnabled public Datetime effective_date;
        @AuraEnabled public String remark;
        @AuraEnabled public List<CategoryListWrapper> category_list;
    }

    public class CategoryListWrapper {
        @AuraEnabled public String category_code;
        @AuraEnabled public String prefix;
    }
}