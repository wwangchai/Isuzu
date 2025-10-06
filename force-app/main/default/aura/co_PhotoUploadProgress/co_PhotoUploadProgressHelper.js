/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : wara.wangchai
**/
({
    getContentVersionFromIdService: function (component, event, helper) {
        if (component.get("v.contentDocumentIds") == undefined) return;
        // Call Apex controller method
        var action = component.get("c.getContentVersionFromId");
        action.setParams({ contentVerionIds: JSON.parse(component.get("v.contentDocumentIds")) });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var contentVersionList = response.getReturnValue();
                component.set("v.contentVersionList", contentVersionList);
                // helper.uploadDocumentService(component, event, helper);
                component.set("v.contentVersionDataList", []);
                helper.getContentVersionDataAsBase64Service(component, event, helper);
            }
        });
        $A.enqueueAction(action);
    },
    getContentVersionDataAsBase64Service: function (component, event, helper) {
        var contentVersionList = component.get("v.contentVersionList");
        var progressIndex = component.get("v.progressIndex");
        if (contentVersionList.length > progressIndex) {
            var contentVersion = contentVersionList[progressIndex];
            // Call Apex controller method
            var action = component.get("c.getContentVersionDataAsBase64");
            action.setParams({ contentVersionId: contentVersion.Id });
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var base64EncodedData = response.getReturnValue();
                    var contentVersionDataList = component.get("v.contentVersionDataList");
                    contentVersionDataList.push({
                        contentVersionId: contentVersion.Id,
                        fileData: base64EncodedData
                    });
                    component.set("v.contentVersionDataList", contentVersionDataList);
                    component.set("v.progressIndex", progressIndex + 1);
                    helper.getContentVersionDataAsBase64Service(component, event, helper);
                }
            });
            $A.enqueueAction(action);
        } else {
            component.set("v.progressIndex", 0);
            helper.uploadDocumentService(component, event, helper);
        }
    },
    uploadDocumentService: function (component, event, helper) {
        var contentVersionList = component.get("v.contentVersionList");
        var progressIndex = component.get("v.progressIndex");
        if (contentVersionList.length > progressIndex) {
            component.set("v.isAllDone", false);
            // var contentVersion = contentVersionList.shift();
            var contentVersion = contentVersionList[progressIndex];
            // var contentDocumentId = contentVersion.ContentDocumentId;
            var categoryCode = contentVersion.Category_Code__c;
            var documentCode = contentVersion.Document_Code__c;
            var documentId = contentVersion.Document_Id__c;
            var fileName = contentVersion.PathOnClient;
            var fileType = contentVersion.FileType;
            // var fileData = contentVersion.File_Data__c;
            var contentVersionDataList = component.get("v.contentVersionDataList");
            var fileData = '';
            for (var i = 0; i < contentVersionDataList.length; i++) {
                if (contentVersionDataList[i].contentVersionId == contentVersion.Id) {
                    fileData = contentVersionDataList[i].fileData;
                    break;
                }
            }
            // Call Apex controller method
            var action = component.get("c.uploadDocument");
            action.setParams({
                workOrderId: component.get("v.workOrderId"),
                contentVersionId: contentVersion.Id,
                categoryCode: categoryCode,
                documentCode: documentCode,
                documentId: documentId,
                fileName: fileName,
                fileType: fileType,
                fileData: fileData,
                isCreate: true
            });
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    contentVersion.IsSynced__c = true;
                    component.set("v.contentVersionList", contentVersionList);
                } else {
                    var errors = response.getError();
                    if (errors) {
                        component.set("v.fileSyncedError", true);
                        contentVersion.IsSynced__c = false;
                        contentVersion.IsSyncedError__c = true;
                        // Process and display error messages
                        errors.forEach(function (error) {
                            console.error(error.message || error.pageErrors[0].message);
                            contentVersion.Synced_Error_Message__c = error.message || error.pageErrors[0].message;
                        });
                        component.set("v.contentVersionList", contentVersionList);
                    }
                }
                component.set("v.progressIndex", progressIndex + 1);
                helper.uploadDocumentService(component, event, helper);
            });
            $A.enqueueAction(action);
        } else {
            component.set("v.isAllDone", true);
            if (component.get("v.fileSyncedError") == false) {
                window.setTimeout(() => {
                    var navigate = component.get("v.navigateFlow");
                    if (navigate) {
                        navigate("NEXT");
                    }
                }, 2000);
            }
        }
    }
})