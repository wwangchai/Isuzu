/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-26-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class CODocumentMasterController {

    public class Input {
        @InvocableVariable
        public CODocumentMasterResponseWrapper response;        
    }

    @InvocableMethod
    public static void process(List<Input> input) {
        CODocumentMasterResponseWrapper responseData = input[0].response; // being called from a screen must be only one input
        // build document master
        List<Master_Category_Doc__c> masterCategoryList = new List<Master_Category_Doc__c>();
        List<Master_Sub_Category_Doc__c> masterSubCategoryWithCodeList = new List<Master_Sub_Category_Doc__c>();
        List<Master_Sub_Category_Doc__c> masterSubCategoryWithDocCodeList = new List<Master_Sub_Category_Doc__c>();
        for (CODocumentMasterResponseWrapper.CategoryWrapper category : responseData.data.category) {
            Master_Category_Doc__c mcd = new Master_Category_Doc__c();
            mcd.Category_Name__c = category.category_name;
            mcd.Category_Code__c = category.category_code;
            mcd.Category_Role__c = category.category_role;
            mcd.Status__c = category.status;
            masterCategoryList.add(mcd);
            for (CODocumentMasterResponseWrapper.SubcategoryWrapper subCategory : category.subcategory) {                
                if (subCategory.mapping_field == null) {
                    Master_Sub_Category_Doc__c msdSub = new Master_Sub_Category_Doc__c();
                    msdSub.Subcategory_Doc_Name__c = subCategory.subcategory_doc_name;
                    msdSub.Subcategory_Code__c = subCategory.subcategory_code;
                    msdSub.Subcategory_Type__c = subCategory.subcategory_type;
                    msdSub.Required_for_Role__c = subCategory.required_for_role;
                    msdSub.Required__c = subCategory.required;
                    msdSub.Prefix__c = subCategory.prefix;
                    msdSub.Master_Category_Doc__r = new Master_Category_Doc__c(Category_Code__c = category.category_code);
                    masterSubCategoryWithCodeList.add(msdSub);
                } else {
                    for (CODocumentMasterResponseWrapper.SubcategoryDocWrapper subCategoryDoc : subCategory.subcategory) {
                        Master_Sub_Category_Doc__c msdSub = new Master_Sub_Category_Doc__c();
                        msdSub.Subcategory_Doc_Name__c = subCategoryDoc.subcategory_doc_name;
                        msdSub.Subcategory_Doc_Code__c = subCategoryDoc.subcategory_doc_code;
                        msdSub.Required__c = subCategoryDoc.required;
                        msdSub.Prefix__c = subCategoryDoc.prefix;
                        msdSub.Subcategory_Type__c = subCategory.subcategory_type;
                        msdSub.Required_for_Role__c = subCategory.required_for_role;
                        msdSub.Mapping_Field__c = subCategory.mapping_field;
                        msdSub.Mapping_Value__c = subCategory.mapping_value;
                        msdSub.Master_Category_Doc__r = new Master_Category_Doc__c(Category_Code__c = category.category_code);
                        masterSubCategoryWithDocCodeList.add(msdSub);
                    }
                }
            }
        }   
        upsert masterCategoryList Category_Code__c;
        upsert masterSubCategoryWithCodeList Subcategory_Code__c;
        upsert masterSubCategoryWithDocCodeList Subcategory_Doc_Code__c;
        // build associate
        List<Associate__c> associateList = new List<Associate__c>();
        List<Map_Associate_With_Master_Category_Doc__c> associateCategoryList = new List<Map_Associate_With_Master_Category_Doc__c>();
        for (CODocumentMasterResponseWrapper.AssociateWrapper associate : responseData.data.associate) {
            Associate__c asa = new Associate__c();
            asa.Associate_Code__c = associate.associate_code;
            asa.Lease_Type__c = associate.lease_type;
            asa.Applicant_Type__c = associate.applicant_type;
            asa.Customer_Type__c = associate.customer_type;
            asa.Revision_No__c = associate.revision_no;
            asa.Effective_Date__c = associate.effective_date;
            asa.Remark__c = associate.remark;
            associateList.add(asa);
            for (CODocumentMasterResponseWrapper.CategoryListWrapper category : associate.category_list) {                
                Map_Associate_With_Master_Category_Doc__c macd = new Map_Associate_With_Master_Category_Doc__c();
                macd.Associate__r = new Associate__c(Revision_No__c = associate.revision_no);
                macd.Category_Code__r = new Master_Category_Doc__c(Category_Code__c = category.category_code);
                macd.Prefix__c = category.prefix;
                macd.Key__c = associate.revision_no + category.category_code;
                associateCategoryList.add(macd);
            }
        }        
        upsert associateList Revision_No__c;
        upsert associateCategoryList Key__c;
    }

}