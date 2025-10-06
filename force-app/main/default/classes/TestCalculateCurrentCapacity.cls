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
private class TestCalculateCurrentCapacity {

    @isTest
    public static void TestCalculateCurrentCapacity() {
        Test.startTest();
        CalculateCurrentCapacity.CalculateCurrentCapacity();
        Test.stopTest();
    }

    @isTest
    public static void TestgetLeadUsers() {
        Test.startTest();
        List<User> result = CalculateCurrentCapacity.getLeadUsers();
        Test.stopTest();
    }

    @isTest
    public static void TestgetLeadsbyOwnerId() {
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Test.startTest();
        List<Lead> result = CalculateCurrentCapacity.getLeadsbyOwnerId(user.Id);
        System.assertEquals(1, result.size(), '');
        Test.stopTest();
    }

    @TestSetup
    static void setupTestData() {
        User user = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Lead leadOwner1 = new Lead(
            FirstName = 'Owner01',
            LastName = 'Owner01',
            Status = 'Open',
            Company = '-',
            Phone = '0',
            Channel__c = 'Call Center',
            Product_Type__c = 'Refinance',
            OwnerId = user.Id
        );
        insert leadOwner1;
    }
}