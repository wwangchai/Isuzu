public with sharing class AssignLeadToQueue {

    @InvocableMethod(label='Assign Lead to Central Queue' description='')
    public static void AssignLeadToQueue() {
        try {
            List<Lead> leadToUpsert = new List<Lead>();
            Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = 'Central Queue'];

            List<Lead> openLeads = getOpenLeads();
            System.debug(openLeads);
            if (!openLeads.isEmpty()) {
                for (Lead lead : openLeads) {
                    lead.Abandon_Lead__c = true;
                    lead.Abandon_Time__c = lead.Abandon_Time__c + 1;
                    lead.Status = 'In Queue';
                    lead.OwnerId = queue.Id;
                    leadToUpsert.add(lead);
                }
            }

            List<User> unfrozenUsers = getUnfrozenUsers();
            for (User user : unfrozenUsers) {
                user.Current_Leads_Per_Day__c = 0;
            }

            if (!leadToUpsert.isEmpty()) {
                update leadToUpsert;
            }
            update unfrozenUsers;

        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }

    public static List<Lead> getOpenLeads() {
        List<Lead> leadsWithQueueOwner = [
            SELECT Id, Abandon_Lead__c, Abandon_Time__c, Status
            FROM Lead 
            WHERE Status IN ('Reassign', 'Open') AND Owner.Type = 'User'
        ];
        return leadsWithQueueOwner;
    }

    public static List<User> getUnfrozenUsers() {
        Set<String> roleNames = new Set<String>{'Team Leader', 'Marketing Officer'};
        List<UserRole> targetRoles = [SELECT Id FROM UserRole WHERE Name IN :roleNames];

        Set<Id> roleIds = new Set<Id>();
        for (UserRole role : targetRoles) {
            roleIds.add(role.Id);
        }

        List<User> unfrozenUsers = [
            SELECT Id, Current_Leads_Per_Day__c
            FROM User 
            WHERE IsActive = true
            AND Id IN (SELECT UserId FROM UserLogin WHERE IsFrozen = false)
            AND UserRoleId IN :roleIds
        ];
        return unfrozenUsers;
    }
}