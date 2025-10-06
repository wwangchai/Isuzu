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
public with sharing class TestLeadAfterUpdateTrigger {

    @isTest
    public static void TestLeadAfterUpdateTrigger() {

        Test.startTest();
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name =: 'Central Queue' LIMIT 1];

        // Case: Change Lead Owner to New User
        Lead leadOwner1 = [SELECT Id, Status, OwnerId FROM Lead WHERE FirstName = 'Owner01' LIMIT 1];
        leadOwner1.Status = 'Waiting for Application';
        leadOwner1.OwnerId = user.Id;
        update leadOwner1;

        // Case: Change Status and Lead Owner
        Lead leadOwner3 = [SELECT Id, Status, OwnerId FROM Lead WHERE FirstName = 'Owner03' LIMIT 1];
        leadOwner3.Status = 'Process';
        leadOwner3.OwnerId = user.Id;
        update leadOwner3;

        Test.stopTest();

    }

    @isTest
    public static void testSkipLoopCase() {
        // Setting up test data for skip loop scenario
        Test.startTest();
        
        String apiUserName = 'til_ict_um@tripetch-isuzu.co.th' + '%';   
        User apiUser = [SELECT Id FROM User WHERE Username LIKE :apiUserName AND IsActive = true LIMIT 1];
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name =: 'Central Queue' LIMIT 1];

        // Create a test Lead
        Lead leadToUpdate = new Lead(
            FirstName = 'SkipLoopLead',
            LastName = 'Test',
            Status = 'Nurtured',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = apiUser.Id
        );
        insert leadToUpdate;

        // Update Lead
        leadToUpdate.Status = 'Waiting for Application'; // Status change
        update leadToUpdate;

        Test.stopTest();

        // Verify that no logs were created for the skipped user
        List<Lead_Status_Log__c> logsForSkipLoopLead = [SELECT Id FROM Lead_Status_Log__c WHERE Lead__c = :leadToUpdate.Id];
        System.assertEquals(0, logsForSkipLoopLead.size(), 'No logs should be created for leads owned by the API user');
    }

    @TestSetup
    static void setupTestData() {
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name =: 'Central Queue' LIMIT 1];
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Lead leadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'Nurtured',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = queue.Id
        );
        insert leadOwner1;

        Lead leadOwner2 = new Lead(
            FirstName = 'Owner02',
            LastName = 'Owner02',
            Status = 'Open',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = queue.Id
        );
        insert leadOwner2;

        Lead leadOwner3 = new Lead(
            FirstName = 'Owner03',
            LastName = 'Owner03',
            Status = 'Reassign',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = queue.Id
        );
        insert leadOwner3;

    }
}