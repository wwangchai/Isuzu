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
private class TestLeadBeforeUpdateTrigger {

    @isTest
    public static void TestLeadAfterUpdateTrigger() {

        Test.startTest();
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        // Case: Lead Owner and Status updated
        Lead leadOwner1 = [SELECT Id, Status, OwnerId FROM Lead WHERE FirstName = 'Owner01' LIMIT 1];
        leadOwner1.Status = 'Waiting for Application';
        update leadOwner1;

        leadOwner1.OwnerId = user.Id;
        update leadOwner1;

        Test.stopTest();
    }

    @TestSetup
    static void setupTestData() {
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name =: 'Central Queue' LIMIT 1];

        Lead leadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'Open',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = queue.Id
        );
        insert leadOwner1;
    }
}