public with sharing class AssignLeadToMember {

    @InvocableMethod(label='Assign Lead on Queue to Marketing Officer' description='')
    public static void AssignLeadToMember() {
        try {
            List<User> unfrozenUsers = getUnfrozenUsers();
            if (!unfrozenUsers.isEmpty()) {
                String queueName = 'Central Queue';
                List<Id> orderedUsers = orderUsers(unfrozenUsers);

                System.debug('----------------------------------------------------------------');
                System.debug('----------------------------------------------------------------');

                Set<Id> userIdSet = new Set<Id>();
                for (User user : unfrozenUsers) {
                    userIdSet.add(user.Id);
                }

                List<Lead> queueLeads = getLeadsWithQueueOwner(queueName, orderedUsers.size());
                if (!queueLeads.isEmpty()) {
                    Set<Id> duplicateLeadIdSet = new Set<Id>();
                    List<DuplicateRecordItem> duplicateRecords = getLeadDuplicateRecord(queueLeads);
                    for (DuplicateRecordItem duplicate : duplicateRecords) {
                        duplicateLeadIdSet.add(duplicate.RecordId);
                    }

                    List<Lead> potentialDuplicateLeads = findPotentialLeadDuplicates(queueLeads);
                    Boolean roundrobin = true;
                    List<Lead> updateLeads = new List<Lead>(); 
                    for (Lead lead : queueLeads) {
                        roundrobin = true;
                        if (!duplicateLeadIdSet.isEmpty()) {
                            if (duplicateLeadIdSet.contains(lead.Id)) {
                                if (!potentialDuplicateLeads.isEmpty()) {
                                    for (Lead duplicateLead : potentialDuplicateLeads) {
                                        if (duplicateLead.Phone == lead.Phone) {
                                            if (duplicateLead.Id != lead.Id) {
                                                if (duplicateLead.Lead_Expiry_Date__c >= lead.Contacted_Date__c.date()) {
                                                    if (!String.valueOf(duplicateLead.OwnerId).startsWith('00G')) {
                                                        if (userIdSet.contains(duplicateLead.OwnerId)) {
                                                            for (User user : unfrozenUsers) {
                                                                if (user.Id == duplicateLead.OwnerId) {
                                                                    Decimal maxCapacity = user.Lead_Max_Capacity__c != null ? user.Lead_Max_Capacity__c : 0;
                                                                    Decimal currentCapacity = user.Lead_Current_Capacity__c != null ? user.Lead_Current_Capacity__c : 0;
                                                                    Decimal maxLeadsPerDay = user.Max_Leads_Per_Day__c;
                                                                    Decimal currentLeadsPerDay = user.Current_Leads_Per_Day__c;
                                                                    
                                                                    if (currentLeadsPerDay < maxLeadsPerDay || maxLeadsPerDay == null) {
                                                                        if (currentCapacity < maxCapacity) {
                                                                            lead.OwnerId = duplicateLead.OwnerId;
                                                                            lead.Status = 'Reopen';
                                                                            lead.Latest_MO_Assigned_On__c = Datetime.now();
                                                                            updateLeads.add(lead);
                                                                            
                                                                            user.Lead_Current_Capacity__c = currentCapacity + 1;
                                                                            user.Current_Leads_Per_Day__c = currentLeadsPerDay + 1;
                                                                            user.Last_Assigned_Datetime__c = Datetime.now();

                                                                            for (Integer i = 0; i < orderedUsers.size(); i++) {
                                                                                if (orderedUsers[i] == user.Id) {
                                                                                    orderedUsers.remove(i);
                                                                                    break;
                                                                                }
                                                                            }
                                                                            roundrobin = false;
                                                                            System.debug(lead.Status + ': ' + lead.Name + ' to ' + duplicateLead.Owner.Username);
                                                                        }
                                                                    }
                                                                    break;
                                                                }
                                                            }
                                                            break;
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        
                        if (roundrobin) {
                            for (User user : unfrozenUsers) {
                                if (user.Id == orderedUsers[0]) {
                                    Decimal maxCapacity = user.Lead_Max_Capacity__c != null ? user.Lead_Max_Capacity__c : 0;
                                    Decimal currentCapacity = user.Lead_Current_Capacity__c != null ? user.Lead_Current_Capacity__c : 0;
                                    Decimal maxLeadsPerDay = user.Max_Leads_Per_Day__c;
                                    Decimal currentLeadsPerDay = user.Current_Leads_Per_Day__c;

                                    if (currentLeadsPerDay < maxLeadsPerDay || maxLeadsPerDay == null) {
                                        if (currentCapacity < maxCapacity) {
                                            lead.OwnerId = user.Id;
                                            lead.Status = lead.Abandon_Lead__c ? 'Reassign' : 'Open'; 
                                            lead.Latest_MO_Assigned_On__c = Datetime.now();
                                            updateLeads.add(lead);
                                            orderedUsers.remove(0);
    
                                            user.Lead_Current_Capacity__c = currentCapacity + 1;
                                            user.Current_Leads_Per_Day__c = currentLeadsPerDay + 1;
                                            user.Last_Assigned_Datetime__c = Datetime.now();

                                            System.debug(lead.Status + ': ' + lead.Name + ' to ' + user.Username);
                                        } else {
                                            orderedUsers.remove(0);
                                        }
                                    } else {
                                        orderedUsers.remove(0);
                                    }
                                    break;
                                }
                            }
                        }

                        if (orderedUsers.size() < 1) {
                            break;
                        }
                    }

                    update unfrozenUsers;
                    update updateLeads;
                }
            }
        } catch (Exception e) {
            System.debug(e.getMessage());
        } 
    }

    public static List<Lead> findPotentialLeadDuplicates(List<Lead> leads) {
        Set<String> phoneNumbers = new Set<String>();
        for (Lead lead : leads) {
            phoneNumbers.add(lead.Phone);
        }

        List<Lead> potentialDuplicates = [ 
            SELECT Id, Name, OwnerId, Owner.Username, Phone, Lead_Expiry_Date__c
            FROM Lead 
            WHERE Phone IN: phoneNumbers 
            ORDER BY Contacted_Date__c DESC
        ];

        return potentialDuplicates;
    }

    public static List<User> getUnfrozenUsers() {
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
        return unfrozenUsers;
    }

    public static List<Lead> getLeadsWithQueueOwner(String queueName, Decimal limitLead) {
        Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = :queueName];

        List<Lead> leadsWithQueueOwner = [
            SELECT Id, Name, Status, OwnerId, Abandon_Lead__c, Contacted_Date__c, Phone, Latest_MO_Assigned_On__c
            FROM Lead WHERE OwnerId =: queue.Id AND Status = 'In Queue'
            ORDER BY 
                Abandon_Lead__c DESC, 
                Contacted_Date__c ASC, 
                Product_Priority__c ASC
        ];
        return leadsWithQueueOwner;
    }

    public static List<DuplicateRecordItem> getLeadDuplicateRecord(List<Lead> leads) {
        List<DuplicateRecordItem> duplicateRecords = [
            SELECT Id, RecordId 
            FROM DuplicateRecordItem
            WHERE RecordId IN: leads
        ];

        return duplicateRecords;
    }

    public static List<Id> orderUsers(List<User> users) {
        Decimal minimum = users[0].Lead_Current_Capacity__c;
        Decimal maximum = users[0].Lead_Max_Capacity__c;
        List<Id> orderedUsers = new List<Id>();

        for (User user : users) {
            if (user.Lead_Current_Capacity__c <= minimum) {
                minimum = user.Lead_Current_Capacity__c;
            }

            if (user.Lead_Max_Capacity__c >= maximum) {
                maximum = user.Lead_Max_Capacity__c;
            }
        }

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

        List<AssignLeadUser> sortUsers = new List<AssignLeadUser>();
        for (Decimal i = minimum; i < maximum; i++) {
            sortUsers = new List<AssignLeadUser>();
            for (AssignLeadUser user : tempUsers) {
                if (user.leadCurrentCapacity <= user.leadMaxCapacity) {
                    if (user.leadCurrentCapacity == i) {
                        sortUsers.add(user);
                    }
                }
            }

            System.debug('round: ' + i); 
            sortUsers.sort(new AssignLeadComparator()); 
            for (AssignLeadUser user : sortUsers) { 
                System.debug(user.userName + '::' + user.leadCurrentCapacity + '::' + user.lastAssignedDatetime); 
                orderedUsers.add(user.userId); 
            } 

            for (AssignLeadUser user : tempUsers) {
                if (user.leadCurrentCapacity <= user.leadMaxCapacity) {
                    if (user.leadCurrentCapacity == i) {
                        user.leadCurrentCapacity += 1;
                        user.lastAssignedDatetime = Datetime.now();
                    }
                }
            }
        }
        return orderedUsers;
    }
}