@isTest
public with sharing class TestDupRecordItemBeforeDeleteTrigger {

    @isTest
    public static void TestDupRecordItemBeforeDeleteTrigger() {
        Test.startTest();
        Lead lead = [SELECT Id FROM Lead WHERE FirstName = 'Owner01' AND Contacted_Date__c=: Date.valueOf('2024-06-30') LIMIT 1];
        DuplicateRecordItem item = [SELECT Id FROM DuplicateRecordItem WHERE RecordId =: lead.Id LIMIT 1];
        delete item;
        Test.stopTest();
    }

    @TestSetup
    static void setupTestData() {
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name =: 'Central Queue' LIMIT 1];

        List<Lead> createLeads = new List<Lead>();
        Lead leadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'Nurtured',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            Contacted_Date__c=Date.valueOf('2024-05-01'),
            OwnerId = user.Id
        );
        createLeads.add(leadOwner1);

        Lead dupleadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'In Queue',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-06-30'),
            OwnerId = queue.Id
        );
        createLeads.add(dupleadOwner1);
        insert createLeads;

        String duplicateRuleName = 'Tripetch_Lead_Duplicate_Rule';
        DuplicateRule duplicateRule = [SELECT Id, DeveloperName FROM DuplicateRule WHERE DeveloperName = :duplicateRuleName LIMIT 1];

        List<DuplicateRecordSet> createRecordSets = new List<DuplicateRecordSet>();
        DuplicateRecordSet dupRecordSet1 = new DuplicateRecordSet(DuplicateRuleId = duplicateRule.Id);
        createRecordSets.add(dupRecordSet1);
        insert createRecordSets;

        List<DuplicateRecordItem> createRecordItems = new List<DuplicateRecordItem>();
        DuplicateRecordItem dupRecordItem1 = new DuplicateRecordItem(RecordId = leadOwner1.Id, DuplicateRecordSetId = dupRecordSet1.Id);
        DuplicateRecordItem dupRecordItem2 = new DuplicateRecordItem(RecordId = dupleadOwner1.Id, DuplicateRecordSetId = dupRecordSet1.Id);
        createRecordItems.add(dupRecordItem1);
        createRecordItems.add(dupRecordItem2);
        insert createRecordItems;
    }
}