@isTest
public with sharing class TestAssignLeadComparator {

    @isTest
    public static void TestAssignLeadComparator() {
        List<User> users = new List<User>();
        User user1 = new User(
            Alias = 'User1',
            Email = 'testuser1@example.com',
            Lead_Current_Capacity__c = 1, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 1,
            Last_Assigned_Datetime__c = Datetime.now() 
        );
        users.add(user1);

        User user2 = new User(
            Alias = 'User2',
            Email = 'testuser2@example.com',
            Lead_Current_Capacity__c = 0, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 2,
            Last_Assigned_Datetime__c = Datetime.now()
        );
        users.add(user2);

        User user3 = new User(
            Alias = 'User3',
            Email = 'testuser3@example.com',
            Lead_Current_Capacity__c = 2, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 3,
            Last_Assigned_Datetime__c = Datetime.now() 
        );
        users.add(user3);

        User user4 = new User(
            Alias = 'User4',
            Email = 'testuser4@example.com',
            Lead_Current_Capacity__c = 2, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 4,
            Last_Assigned_Datetime__c = Datetime.now().addSeconds(-1000)
        );
        users.add(user4);

        User user5 = new User(
            Alias = 'User5',
            Email = 'testuser5@example.com',
            Lead_Current_Capacity__c = 2, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 5,
            Last_Assigned_Datetime__c = Datetime.now().addSeconds(1000)
        );
        users.add(user5);

        User user6 = new User(
            Alias = 'User6',
            Email = 'testuser6@example.com',
            Lead_Current_Capacity__c = 2, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 6,
            Last_Assigned_Datetime__c = Datetime.now()
        );
        users.add(user6);

        User user7 = new User(
            Alias = 'User7',
            Email = 'testuser7@example.com',
            Lead_Current_Capacity__c = 2, 
            Lead_Max_Capacity__c = 6,
            Lead_Sequence__c = 7,
            Last_Assigned_Datetime__c = Datetime.now()
        );
        users.add(user7);
        
        List<AssignLeadUser> tempUsers = new List<AssignLeadUser>();
        for (User u : users) {
            tempUsers.add(new AssignLeadUser(
                u.Id, 
                u.Lead_Current_Capacity__c, 
                u.Lead_Max_Capacity__c, 
                u.Last_Assigned_Datetime__c, 
                u.Lead_Sequence__c, 
                u.UserName
            ));
        }

        Test.startTest();
        tempUsers.sort(new AssignLeadComparator());
        Test.stopTest();
    }
}