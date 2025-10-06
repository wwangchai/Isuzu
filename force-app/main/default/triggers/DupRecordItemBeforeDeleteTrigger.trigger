trigger DupRecordItemBeforeDeleteTrigger on DuplicateRecordItem (before delete) {
    List<Lead> leadsToInsert = new List<Lead>();
    String queueName = 'Merged Queue';
    Group queue = [SELECT Id FROM Group WHERE Type = 'Queue' AND Name = :queueName];

    for (Integer i = 0; i < Trigger.old.size(); i++) {
        DuplicateRecordItem currentItem = Trigger.old[i];
        if (String.valueOf(currentItem.RecordId).startsWith('00Q')) {
            List<Lead> deletedLeads = [
                SELECT Id, Phone, FirstName, LastName, Company, Product_Type__c, 
                    Channel__c, Sub_Channel__c, Contacted_Date__c, Status, MobilePhone, Email
                FROM Lead 
                WHERE Id =: currentItem.RecordId 
                ALL ROWS
            ];

            if (!deletedLeads.isEmpty()) {
                for (Lead currentLead : deletedLeads) {
                    Lead cloneLead = currentLead.clone(false, true, true, false);
                    cloneLead.Merged_Record__c = 'Yes';
                    cloneLead.OwnerId = queue.Id;
                    leadsToInsert.add(cloneLead);
                }
            }
        }
    }

    if (!leadsToInsert.isEmpty()) {
        insert leadsToInsert;
    }
}