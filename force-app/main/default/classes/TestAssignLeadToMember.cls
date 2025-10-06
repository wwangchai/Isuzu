/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestAssignLeadToMember {

    @isTest
    public static void TestAssignLeadToMember() {
        Test.startTest();
        AssignLeadToMember.AssignLeadToMember();
        Test.stopTest();
    }

    @isTest
    public static void TestorderUsers() {
        List<User> users = new List<User>();
        for(Integer i=1; i<=5; i++) {
            User u = new User(
                Alias = 'U' + i,
                Email = 'testuser' + i + '@example.com',
                Lead_Current_Capacity__c = i * 2, 
                Lead_Max_Capacity__c = i * 10
            );
            users.add(u);
        }
       
        Test.startTest();
        List<Id> result = AssignLeadToMember.orderUsers(users);
        Test.stopTest();
    }

    @isTest
    public static void TestgetLeadDuplicateRecord() {
        List<Lead> leads = [SELECT Id, Phone, IsDeleted, Contacted_Date__c, Lead_Expiry_Date__c FROM Lead WHERE FirstName = 'Owner02' LIMIT 1];

        Test.startTest();
        List<DuplicateRecordItem> result = AssignLeadToMember.getLeadDuplicateRecord(leads);
        Test.stopTest();
    }

    @isTest
    public static void TestfindPotentialLeadDuplicates() {
        List<Lead> leads = [SELECT Id, Phone, IsDeleted, Contacted_Date__c, Lead_Expiry_Date__c FROM Lead WHERE FirstName = 'Owner02' LIMIT 1];
        
        Test.startTest();
        List<Lead> result = AssignLeadToMember.findPotentialLeadDuplicates(leads);
        Test.stopTest();
    }

    @isTest
    public static void TestgetLeadsWithQueueOwner() {
        Test.startTest();
        List<Lead> result = AssignLeadToMember.getLeadsWithQueueOwner('Central Queue', 10);
        Test.stopTest();
    }

    @isTest
    public static void TestgetUnfrozenUsers() {
        Test.startTest();
        List<User> result = AssignLeadToMember.getUnfrozenUsers();
        Test.stopTest();
    }

    @TestSetup
    static void setupTestData() {
        Set<String> roleNames = new Set<String>{'Team Leader', 'Marketing Officer'};
        List<UserRole> targetRoles = [SELECT Id FROM UserRole WHERE Name IN :roleNames];

        Set<Id> roleIds = new Set<Id>();
        for (UserRole role : targetRoles) {
            roleIds.add(role.Id);
        }

        List<User> users = [
            SELECT Id, FirstName, LastName, Username, Lead_Current_Capacity__c, Lead_Max_Capacity__c, Last_Assigned_Datetime__c, Free_Capacity_Amount__c
            FROM User 
            WHERE IsActive = true AND Free_Capacity__c = true
            AND Id IN (SELECT UserId FROM UserLogin WHERE IsFrozen = false)
            AND UserRoleId IN :roleIds
            ORDER BY 
                Free_Capacity_Amount__c DESC,
                Last_Assigned_Datetime__c ASC,
                Lead_Sequence__c ASC
            LIMIT 1
        ];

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
            OwnerId = users[0].Id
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

        Lead leadOwner3 = new Lead(
            FirstName = 'Owner03',
            LastName = 'Owner03',
            Status = 'In Queue',
            Company = '-',
            Phone = '1',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-07-01'),
            OwnerId = queue.Id
        );
        createLeads.add(leadOwner3);

        Lead leadOwner4 = new Lead(
            FirstName = 'Owner04',
            LastName = 'Owner04',
            Status = 'In Queue',
            Company = '-',
            Phone = '2',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-07-01'),
            OwnerId = queue.Id
        );
        createLeads.add(leadOwner4);

        Lead dupleadOwner3 = new Lead(
            FirstName = 'Owner05',
            LastName = 'Owner05',
            Status = 'Nurtured',
            Company = '-',
            Phone = '1',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-06-01'),
            OwnerId = users[0].Id
        );
        createLeads.add(dupleadOwner3);
        insert createLeads;

        String duplicateRuleName = 'Tripetch_Lead_Duplicate_Rule';
        DuplicateRule duplicateRule = [SELECT Id, DeveloperName FROM DuplicateRule WHERE DeveloperName = :duplicateRuleName LIMIT 1];

        List<DuplicateRecordSet> createRecordSets = new List<DuplicateRecordSet>();
        DuplicateRecordSet dupRecordSet1 = new DuplicateRecordSet(DuplicateRuleId = duplicateRule.Id);
        DuplicateRecordSet dupRecordSet2 = new DuplicateRecordSet(DuplicateRuleId = duplicateRule.Id);
        createRecordSets.add(dupRecordSet1);
        createRecordSets.add(dupRecordSet2);
        insert createRecordSets;

        List<DuplicateRecordItem> createRecordItems = new List<DuplicateRecordItem>();
        DuplicateRecordItem dupRecordItem1 = new DuplicateRecordItem(RecordId = leadOwner1.Id, DuplicateRecordSetId = dupRecordSet1.Id);
        DuplicateRecordItem dupRecordItem2 = new DuplicateRecordItem(RecordId = dupleadOwner1.Id, DuplicateRecordSetId = dupRecordSet1.Id);
        DuplicateRecordItem dupRecordItem3 = new DuplicateRecordItem(RecordId = leadOwner3.Id, DuplicateRecordSetId = dupRecordSet2.Id);
        DuplicateRecordItem dupRecordItem4 = new DuplicateRecordItem(RecordId = dupleadOwner3.Id, DuplicateRecordSetId = dupRecordSet2.Id);

        createRecordItems.add(dupRecordItem1);
        createRecordItems.add(dupRecordItem2);
        createRecordItems.add(dupRecordItem3);
        createRecordItems.add(dupRecordItem4);
        insert createRecordItems;

        // Lead updateLead = [SELECT Id, OwnerId FROM Lead WHERE FirstName = 'Owner01' LIMIT 1];
        // updateLead.OwnerId = users[0].Id;
        // update updateLead;
    }
}