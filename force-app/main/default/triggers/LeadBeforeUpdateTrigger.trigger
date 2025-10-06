trigger LeadBeforeUpdateTrigger on Lead (before update) {

    for (Integer i = 0; i < Trigger.new.size(); i++) {
        Lead currentLead = Trigger.new[i];
        Lead previousLead = Trigger.old[i];

        if (currentLead.Status != previousLead.Status) {
            currentLead.Start_Duration_Date__c = Datetime.now();
        }

        if (currentLead.OwnerId != previousLead.OwnerId) {
            currentLead.Start_Duration_Date__c = Datetime.now();
            if (!String.valueOf(currentLead.OwnerId).startsWith('00G')) {
                currentLead.Latest_MO_Assigned_On__c = Datetime.now();
            }
        }
    }
}