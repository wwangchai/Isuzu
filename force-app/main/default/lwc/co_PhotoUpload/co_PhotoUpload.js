/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-28-2025
 * @last modified by  : wara.wangchai
**/
import { LightningElement, api, wire } from 'lwc';
import CO_FILE_UPLOAD_CATEGORY_NOT_FOUND from '@salesforce/label/c.CO_FILE_UPLOAD_CATEGORY_NOT_FOUND';
import updateFileMetadata from '@salesforce/apex/FlowFileMatadataService.updateFileMetadata';
import deleteFile from '@salesforce/apex/FlowFileMatadataService.deleteFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import { getRecord } from 'lightning/uiRecordApi';
import { publish, MessageContext } from 'lightning/messageService';
import WORKORDER_SCREEN_FLOW_CHANNEL from '@salesforce/messageChannel/WorkOrderScreenFlowMessageChannel__c';

// File Upload Settings
const METADATA_RECORD_ID = 'm08Az00000Ji0ivIAB';
const METADATA_FIELDS = [
    'File_Upload_Settings__mdt.Accepted_Format__c'
];

export default class Co_PhotoUpload extends LightningElement {
    @api selected = 0; // ส่งออกให้ Flow ใช้ตัดสินใจหลังจอ (outputOnly)
    @api workOrderId;
    @api subCategoryDocJson;
    @api contenVersionJson;
    @api contentDocumentIdsJson;
    subCategoryDocList = [];
    contenVersionList = [];
    documentWrapper = [];
    allowMultiple = false;
    categoryNotFound = false;

    /** setting up lwc communication over flow screen */
    @wire(MessageContext)
    messageContext;

    @wire(getRecord, { recordId: METADATA_RECORD_ID, fields: METADATA_FIELDS })
    metadataRecord;

    get acceptedFormats() {
        const rawValue = this.metadataRecord?.data?.fields?.Accepted_Format__c?.value;
        console.log('rawValue: ', rawValue);
        if (!rawValue) {
            return '';
        }
        return rawValue
            .split(',')                // turn into array
            .map(ext => '.' + ext.trim().toLowerCase()) // add dot, normalize
            .join(',');                // back to string
    }

    label = {
        CO_FILE_UPLOAD_CATEGORY_NOT_FOUND
    };

    connectedCallback() {
        // console.log('subCategoryDocJson', this.subCategoryDocJson);
        console.log('contenVersionJson', typeof this.contenVersionJson);
        try {
            if (this.subCategoryDocJson && this.subCategoryDocJson != null && this.subCategoryDocJson != 'null' && typeof this.subCategoryDocJson != 'undefined') {
                this.subCategoryDocList = JSON.parse(this.subCategoryDocJson);
                if (this.contenVersionJson && this.contenVersionJson != null && this.contenVersionJson != 'null' && typeof this.contenVersionJson != 'undefined') {
                    this.contenVersionList = JSON.parse(this.contenVersionJson);
                }
                for (var i = 0; i < this.subCategoryDocList.length; i++) {
                    var subCategoryDoc = this.subCategoryDocList[i];
                    var isFoundDocument = false;
                    var documentId = "";
                    var documentLink = "";
                    var fileName = "";
                    for (var j = 0; j < this.documentWrapper.length; j++) {
                        var document = this.documentWrapper[j];
                        if (document.category_code == subCategoryDoc.Category_Code__c) {
                            var isUploaded = false;
                            // existing file
                            for (var k = 0; k < this.contenVersionList.length; k++) {
                                var contenVersion = this.contenVersionList[k];
                                if (contenVersion.Document_Code__c == subCategoryDoc.Subcategory_Doc_Code__c) {
                                    documentId = contenVersion.Document_Id__c;
                                    documentLink = contenVersion.File_Link__c;
                                    fileName = contenVersion.Title;
                                    isUploaded = true;
                                    break;
                                }
                            }
                            isFoundDocument = true;
                            var subcategory = document.subcategory;
                            subcategory.push({
                                document_name: subCategoryDoc.Subcategory_Doc_Name__c,
                                document_code: subCategoryDoc.Subcategory_Doc_Code__c,
                                document_id: documentId,
                                document_link: documentLink,
                                required: subCategoryDoc.Required__c,
                                file_name: fileName,
                                uploaded: isUploaded
                            });
                            break;
                        }
                    }
                    if (!isFoundDocument) {
                        var isUploaded = false;
                        // existing file
                        for (var k = 0; k < this.contenVersionList.length; k++) {
                            var contenVersion = this.contenVersionList[k];
                            if (contenVersion.Document_Code__c == subCategoryDoc.Subcategory_Doc_Code__c) {
                                documentId = contenVersion.Document_Id__c;
                                documentLink = contenVersion.File_Link__c;
                                fileName = contenVersion.Title;
                                isUploaded = true;
                                // console.log('documentId: ' + documentId);
                                // console.log('documentLink: ' + documentLink);
                                // console.log('fileName: ' + fileName);
                                break;
                            }
                        }
                        var subcategory = [];
                        subcategory.push({
                            document_name: subCategoryDoc.Subcategory_Doc_Name__c,
                            document_code: subCategoryDoc.Subcategory_Doc_Code__c,
                            document_id: documentId,
                            document_link: documentLink,
                            required: subCategoryDoc.Required__c,
                            file_name: fileName,
                            uploaded: isUploaded
                        });
                        this.documentWrapper.push({
                            category_code: subCategoryDoc.Category_Code__c,
                            category_name: subCategoryDoc.Category_Name__c,
                            subcategory: subcategory
                        });
                    }
                }
                // dispatch json string of content document id
                const contentDocumentIds = [];
                for (var i = 0; i < this.documentWrapper.length; i++) {
                    var document = this.documentWrapper[i];
                    for (var j = 0; j < document.subcategory.length; j++) {
                        var subcategory = document.subcategory[j];
                        if (subcategory.uploaded) {
                            contentDocumentIds.push(subcategory.document_id);
                        }
                    }
                }
                this.dispatchEvent(new FlowAttributeChangeEvent('contentDocumentIdsJson', JSON.stringify(contentDocumentIds)));
                console.log(this.documentWrapper);
            } else {
                this.categoryNotFound = true;
            }
            this.publishRequiredFileValidation();
        } catch (e) {
            console.log(e);
        }

    }

    handleUploadFinished(event) {
        const uploadedFiles = event.detail.files;
        const docName = event.target.dataset.docName;
        const docCode = event.target.dataset.docCode;
        const cateCode = event.target.dataset.cateCode;
        uploadedFiles.forEach(file => {
            console.log('File uploaded: ' + file.name + ' → ' + file.documentId);
            // update file name
            for (var i = 0; i < this.documentWrapper.length; i++) {
                var document = this.documentWrapper[i];
                for (var j = 0; j < document.subcategory.length; j++) {
                    var subcategory = document.subcategory[j];
                    console.log('subcategory.document_code: ' + subcategory.document_code + ' docCode: ' + docCode);
                    if (subcategory.document_code == docCode) {
                        subcategory.file_name = file.name;
                        subcategory.document_id = file.documentId;
                        subcategory.uploaded = true;
                        console.log(this.documentWrapper);
                        this.documentWrapper = [...this.documentWrapper];
                        break;
                    }
                }
            }
            // Call Apex to update custom field(s)
            updateFileMetadata({ contentDocumentId: file.documentId, documentCode: docCode, documentName: docName, docuemntId: '', categoryCode: cateCode })
                .then(() => {
                    console.log('File metadata updated');
                })
                .catch(error => {
                    console.error('Error updating file metadata', error);
                });
            // dispatch json string of content document id
            const contentDocumentIds = [];
            for (var i = 0; i < this.documentWrapper.length; i++) {
                var document = this.documentWrapper[i];
                for (var j = 0; j < document.subcategory.length; j++) {
                    var subcategory = document.subcategory[j];
                    if (subcategory.uploaded) {
                        contentDocumentIds.push(subcategory.document_id);
                    }
                }
            }
            this.publishRequiredFileValidation();
            this.dispatchEvent(new FlowAttributeChangeEvent('contentDocumentIdsJson', JSON.stringify(contentDocumentIds)));
        });
    }

    handleDeleteFile(event) {
        if (confirm("Are you sure you want to delete this file?")) {
            const fileId = event.target.dataset.fileId;
            // Call Apex to delete file
            deleteFile({ contentVersionId: fileId })
                .then(() => {
                    console.log('File deleted ' + fileId);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'File Deletion',
                            message: 'File deleted successfully',
                            variant: 'success'
                        })
                    );
                    // update document wrapper
                    for (var i = 0; i < this.documentWrapper.length; i++) {
                        var document = this.documentWrapper[i];
                        for (var j = 0; j < document.subcategory.length; j++) {
                            var subcategory = document.subcategory[j];
                            if (subcategory.document_id == fileId) {
                                subcategory.uploaded = false;
                                this.documentWrapper = [...this.documentWrapper];
                                break;
                            }
                        }
                    }
                    this.publishRequiredFileValidation();
                })
                .catch(error => {
                    console.error('Error deleting file', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'File Deletion',
                            message: 'Failed to delete file',
                            variant: 'error'
                        })
                    );
                });
        }
    }

    // @api
    // validate() {
    //     var isAllRequiredUploaded = true;
    //     for (var i = 0; i < this.documentWrapper.length; i++) {
    //         var document = this.documentWrapper[i];
    //         for (var j = 0; j < document.subcategory.length; j++) {
    //             var subcategory = document.subcategory[j];
    //             if (subcategory.required == true && !subcategory.uploaded) {
    //                 isAllRequiredUploaded = false;
    //                 break;
    //             }
    //         }
    //     }
    //     if (!isAllRequiredUploaded) {
    //         return {
    //             isValid: false,
    //             errorMessage: 'Please upload a file before continuing'
    //         };
    //     }
    //     // alert(this.contentDocumentIdsJson);
    //     return { isValid: true };
    // }

    publishRequiredFileValidation() {
        var isAllRequiredUploaded = true;
        for (var i = 0; i < this.documentWrapper.length; i++) {
            var document = this.documentWrapper[i];
            for (var j = 0; j < document.subcategory.length; j++) {
                var subcategory = document.subcategory[j];
                if (subcategory.required == true && !subcategory.uploaded) {
                    isAllRequiredUploaded = false;
                    break;
                }
            }
        }
        publish(this.messageContext, WORKORDER_SCREEN_FLOW_CHANNEL, {
            isAllRequiredUploaded: isAllRequiredUploaded
        });
    }
}