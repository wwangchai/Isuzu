trigger LeadAfterUpdateTrigger on Lead (after update) {
    List<Lead_Status_Log__c> logsToUpsert = new List<Lead_Status_Log__c>();
    String apiUserName = 'til_ict_um@tripetch-isuzu.co.th' + '%';   
    User apiUser = [SELECT Id FROM User WHERE Username LIKE :apiUserName];
    Boolean apiUserExist = (apiUser != null) ? true : false;


    for (Integer i = 0; i < Trigger.new.size(); i++) {       
        Lead currentLead = Trigger.new[i];
        Lead previousLead = Trigger.old[i];
        Boolean skipLoop = (apiUserExist && previousLead.OwnerId == apiUser.Id) ? true : false;

        if (skipLoop) {
            continue;
        }

        List<Lead_Status_Log__c> logStatus = [
            SELECT Id, OwnerId, In_Queue_Duration__c, Open_Duration__c, Reopen_Duration__c, Reassign_Duration__c, On_Process_Duration__c, Callback_Required_Duration__c,
                Waiting_for_Application_Duration__c, Nurtured_Duration__c, Completed_Duration__c
            FROM Lead_Status_Log__c  
            WHERE Lead__c =: previousLead.Id AND OwnerId =: previousLead.OwnerId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        Lead_Status_Log__c currentLog;
        if (logStatus.isEmpty()) {
            currentLog = new Lead_Status_Log__c();
            currentLog.Lead__c = previousLead.Id;
            currentLog.Assigned_On__c = previousLead.Latest_MO_Assigned_On__c;
            currentLog.OwnerId = previousLead.OwnerId;
        } else {
            currentLog = logStatus[0];
        }

        if (currentLead.Status != previousLead.Status) {
            switch on previousLead.Status {
                when 'In Queue' {
                    currentLog.In_Queue_Duration__c = previousLead.Time_Duration__c;
                } when 'Open' {
                    currentLog.Open_Duration__c = previousLead.Time_Duration__c;
                } when 'Reopen' {
                    currentLog.Reopen_Duration__c = previousLead.Time_Duration__c;
                } when 'Reassign' {
                    currentLog.Reassign_Duration__c = previousLead.Time_Duration__c;
                } when 'On Process' {
                    currentLog.On_Process_Duration__c = previousLead.Time_Duration__c;
                } when 'Callback Required' {
                    currentLog.Callback_Required_Duration__c = previousLead.Time_Duration__c;
                } when 'Waiting for Application' {
                    currentLog.Waiting_for_Application_Duration__c = previousLead.Time_Duration__c;
                } when 'Nurtured' {
                    currentLog.Nurtured_Duration__c = previousLead.Time_Duration__c;
                } when 'Completed ' {
                    currentLog.Completed_Duration__c = previousLead.Time_Duration__c;
                }
            }
        }

        if (currentLead.OwnerId != previousLead.OwnerId) {
            if (currentLead.OwnerId != currentLog.OwnerId) {
                if (!String.valueOf(currentLead.OwnerId).startsWith('00G')) {
                    Lead_Status_Log__c newLog = new Lead_Status_Log__c();
                    newLog.Lead__c = currentLead.Id;
                    newLog.Assigned_On__c = Datetime.now();
                    newLog.OwnerId = currentLead.OwnerId;
    
                    logsToUpsert.add(newLog);
                }
            }
        }

        logsToUpsert.add(currentLog);
    }

    if (!logsToUpsert.isEmpty()) {
        upsert logsToUpsert;
    }
}