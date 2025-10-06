public with sharing class CalculateCurrentCapacity {

    @InvocableMethod(label='Calculate Current Capacity' description='')
    public static void CalculateCurrentCapacity() {
        try {
            List<User> leadUsers = getLeadUsers();

            if (!leadUsers.isEmpty()) {
                for (User user : leadUsers) {
                    List<Lead> leads = getLeadsbyOwnerId(user.Id);
                    user.Lead_Current_Capacity__c = !leads.isEmpty() ? leads.size() : 0;
                }

                update leadUsers;
            }

        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }

    public static List<User> getLeadUsers() {
        Set<String> roleNames = new Set<String>{'Team Leader', 'Marketing Officer'};
        List<UserRole> targetRoles = [SELECT Id FROM UserRole WHERE Name IN :roleNames];

        Set<Id> roleIds = new Set<Id>();
        for (UserRole role : targetRoles) {
            roleIds.add(role.Id);
        }

        List<User> leadUsers = [
            SELECT Id, FirstName, LastName, Username, Lead_Current_Capacity__c
            FROM User 
            WHERE UserRoleId IN :roleIds
        ];
        return leadUsers;
    }

    public static List<Lead> getLeadsbyOwnerId(Id ownerId) {
        Date today = Date.today();
        List<Lead> leads = [
            SELECT Id
            FROM Lead 
            WHERE OwnerId = : ownerId
            AND (Status IN ('Open', 'Reassign', 'Reopen', 'On Process')
                    OR (Status = 'Callback Required' AND DAY_ONLY(Callback_Date_Time__c) = :today))
        ];
        return leads;
    }

}