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
private class TestAssignLeadToQueue {

    @isTest
    public static void TestAssignLeadToQueue() {
        Set<String> roleNames = new Set<String>{'Team Leader', 'Marketing Officer'};
        List<UserRole> targetRoles = [SELECT Id FROM UserRole WHERE Name IN :roleNames];

        Set<Id> roleIds = new Set<Id>();
        for (UserRole role : targetRoles) {
            roleIds.add(role.Id);
        }

        List<User> users = [
            SELECT Id, FirstName, LastName, Username
            FROM User 
            WHERE IsActive = true
            AND UserRoleId IN :roleIds
            ORDER BY 
                Free_Capacity_Amount__c DESC,
                Last_Assigned_Datetime__c ASC,
                Lead_Sequence__c ASC
            LIMIT 1
        ];


        List<Lead> leads = [SELECT Id, Phone, OwnerId FROM Lead WHERE Phone = '0'];
        for (Lead lead : leads) {
            lead.OwnerId = users[0].Id;
        }
        update leads;

        Test.startTest();
        AssignLeadToQueue.AssignLeadToQueue();
        Test.stopTest();
    }

    @isTest
    public static void TestgetOpenLeads() {
        Test.startTest();
        List<Lead> result = AssignLeadToQueue.getOpenLeads();
        Test.stopTest();
    }

    @isTest
    public static void TestgetUnfrozenUsers() {
        Test.startTest();
        List<User> result = AssignLeadToQueue.getUnfrozenUsers();
        Test.stopTest();
    }

    @TestSetup
    static void setupTestData() {
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = 'Central Queue' LIMIT 1];

        List<Lead> createLeads = new List<Lead>();
        Lead leadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'Open',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            Contacted_Date__c=Date.valueOf('2024-03-01'),
            OwnerId = queue.Id
        );
        createLeads.add(leadOwner1);

        Lead leadOwner2 = new Lead(
            FirstName = 'Owner02',
            LastName = 'Owner02',
            Status = 'Open',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-04-30'),
            OwnerId = queue.Id
        );
        createLeads.add(leadOwner2);

        Lead leadOwner3 = new Lead(
            FirstName = 'Owner03',
            LastName = 'Owner03',
            Status = 'Open',
            Company = '-',
            Phone = '1',
            Channel__c = 'Call Center',
            Product_Type__c = 'Personal Loan',
            Contacted_Date__c=Date.valueOf('2024-04-01'),
            OwnerId = queue.Id
        );
        createLeads.add(leadOwner3);
        insert createLeads;
    }
}