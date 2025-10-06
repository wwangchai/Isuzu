@isTest
public with sharing class TestAssignLeadUser {
  
    @isTest
    public static void TestAssignLeadUser() {
        Set<String> roleNames = new Set<String>{'Team Leader', 'Marketing Officer'};
        List<UserRole> targetRoles = [SELECT Id FROM UserRole WHERE Name IN :roleNames];

        Set<Id> roleIds = new Set<Id>();
        for (UserRole role : targetRoles) {
            roleIds.add(role.Id);
        }

        List<User> unfrozenUsers = [
            SELECT Id, UserName, Lead_Current_Capacity__c, Lead_Max_Capacity__c, Last_Assigned_Datetime__c, Lead_Sequence__c, 
                Current_Leads_Per_Day__c, Max_Leads_Per_Day__c
            FROM User 
            WHERE IsActive = true AND Free_Capacity__c = true AND Free_Leads_Per_Day__c = true
            AND Id IN (SELECT UserId FROM UserLogin WHERE IsFrozen = false)
            AND UserRoleId IN :roleIds
            ORDER BY 
                Free_Capacity_Amount__c DESC,
                Last_Assigned_Datetime__c ASC,
                Lead_Sequence__c ASC
        ];

        Test.startTest();
        List<AssignLeadUser> tempUsers = new List<AssignLeadUser>();
        for (User u : unfrozenUsers) {
            tempUsers.add(new AssignLeadUser(
                u.Id, 
                u.Lead_Current_Capacity__c, 
                u.Lead_Max_Capacity__c, 
                u.Last_Assigned_Datetime__c, 
                u.Lead_Sequence__c, 
                u.UserName
            ));
        }
        Test.stopTest();
    }
}