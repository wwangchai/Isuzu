@isTest
private class CODocumentMasterResponseWrapperTest {
    @isTest
    static void testWrapperStructure() {
        // สร้าง main wrapper
        CODocumentMasterResponseWrapper wrapper = new CODocumentMasterResponseWrapper();
        wrapper.status_code = '200';
        wrapper.message_status = 'SUCCESS';

        // เตรียม Category
        CODocumentMasterResponseWrapper.CategoryWrapper category = new CODocumentMasterResponseWrapper.CategoryWrapper();
        category.category_code = 'CAT01';
        category.category_name = 'Main Category';
        category.status = 'ACTIVE';

        // SubcategoryDoc
        CODocumentMasterResponseWrapper.SubcategoryDocWrapper subDoc = new CODocumentMasterResponseWrapper.SubcategoryDocWrapper();
        subDoc.subcategory_doc_code = 'DOC001';
        subDoc.subcategory_doc_name = 'Document Name';
        subDoc.required = true;
        subDoc.prefix = 'DOC';

        // Subcategory
        CODocumentMasterResponseWrapper.SubcategoryWrapper sub = new CODocumentMasterResponseWrapper.SubcategoryWrapper();
        sub.subcategory_code = 'SUB01';
        sub.subcategory_type = 'TYPE_A';
        sub.subcategory_doc_name = 'Sub Doc Name';
        sub.mapping_field = 'FieldX';
        sub.mapping_value = 'ValueX';
        sub.required = true;
        sub.required_for_role = 'ADMIN';
        sub.prefix = 'SUB';
        sub.subcategory = new List<CODocumentMasterResponseWrapper.SubcategoryDocWrapper>{ subDoc };

        category.subcategory = new List<CODocumentMasterResponseWrapper.SubcategoryWrapper>{ sub };

        // Associate
        CODocumentMasterResponseWrapper.AssociateWrapper associate = new CODocumentMasterResponseWrapper.AssociateWrapper();
        associate.associate_code = 'AS001';
        associate.lease_type = 'LEASE_A';
        associate.applicant_type = 'PERSONAL';
        associate.customer_type = 'VIP';
        associate.revision_no = '1';
        associate.effective_date = System.now();
        associate.remark = 'Test Remark';

        CODocumentMasterResponseWrapper.CategoryListWrapper catList = new CODocumentMasterResponseWrapper.CategoryListWrapper();
        catList.category_code = 'CAT01';
        catList.prefix = 'C';

        associate.category_list = new List<CODocumentMasterResponseWrapper.CategoryListWrapper>{ catList };

        // ใส่ลงใน DataWrapper
        CODocumentMasterResponseWrapper.DataWrapper data = new CODocumentMasterResponseWrapper.DataWrapper();
        data.category = new List<CODocumentMasterResponseWrapper.CategoryWrapper>{ category };
        data.associate = new List<CODocumentMasterResponseWrapper.AssociateWrapper>{ associate };

        wrapper.data = data;

        // Assert
        System.assertEquals('200', wrapper.status_code);
        System.assertEquals('SUCCESS', wrapper.message_status);
        System.assertEquals(1, wrapper.data.category.size());
        System.assertEquals(1, wrapper.data.associate.size());

        System.assertEquals('CAT01', wrapper.data.category[0].category_code);
        System.assertEquals('SUB01', wrapper.data.category[0].subcategory[0].subcategory_code);
        System.assertEquals('DOC001', wrapper.data.category[0].subcategory[0].subcategory[0].subcategory_doc_code);

        System.assertEquals('AS001', wrapper.data.associate[0].associate_code);
        System.assertEquals('CAT01', wrapper.data.associate[0].category_list[0].category_code);
    }
}