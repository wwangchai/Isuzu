import { LightningElement, track } from 'lwc';
import getAccessToken  from '@salesforce/apex/MssApiPocController.getAccessToken';
import getRefreshToken from '@salesforce/apex/MssApiPocController.refreshAccessToken';
import getXDeasyLink   from '@salesforce/apex/MssApiPocController.getXDeasyLink';
import getXDeasyData   from '@salesforce/apex/MssApiPocController.getXDeasyData';


export default class mssapipoc extends LightningElement {
     @track isLoading = false;
    // Token
    token        = '';
    refreshToken = '';
    error        = '';

    // X-DEasy
    applicationNo = '';
    firstName     = '';
    lastName      = '';
    userEmail     = '';
    linkUrl       = '';
    xdeasyData    = null;

    // —— Access & Refresh ——
    handleGetToken() {
        console.log('🔔 handleGetToken fired!'); 

        getAccessToken()
        .then(res => {
            console.log('🔔 then got:', res);
            if (res && res.data && res.data.accessToken) {
                this.token = res.data.accessToken;
                this.refreshToken = res.data.refreshToken;
                console.log('Access Token:', this.token);
            } else {
                console.warn('Unexpected response shape:', res);
            }
        })
        .catch(err => {
            console.error('🔴 .catch() got called:', err);
            this.error = JSON.stringify(err);
            this.token = undefined;
        });
    }
    handleRefreshToken() {
        getRefreshToken({
            accessToken: this.token,
            refreshToken: this.refreshToken
        })
        .then(res => {
            this.token        = res.data.accessToken;
            this.refreshToken = res.data.refreshToken;
            this.error        = undefined;
        })
        .catch(err => {
            this.error = JSON.stringify(err);
            this.token = undefined;
        });
    }

    handleGetAndOpenLink() {
        this.isLoading = true;
        this.error     = '';
        getXDeasyLink()
        .then(res => {
            if (res && res.data && res.data.xdeasyLink) {
                this.linkUrl = res.data.xdeasyLink;
                window.open(this.linkUrl, '_blank');
            } else {
                this.error = 'ไม่พบลิงก์จาก API';
            }
        })
        .catch(err => {
            this.error = JSON.stringify(err);
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    // —— X-DEasy Link ——
    handleGetLink() {
        console.log('🔔 handleGetLink fired!');
        getXDeasyLink()
            .then(res => {
            console.log('🔔 getXDeasyLink .then:', res);
            this.linkUrl = res.data.xdeasyLink;
            this.error   = undefined;
            })
            .catch(err => {
            console.error('🔴 getXDeasyLink .catch:', err);
            this.error   = JSON.stringify(err);
            this.linkUrl = undefined;
            });
    }


    // —— X-DEasy Data ——
    handleGetData() {
        getXDeasyData({ mssApplicationNo: this.applicationNo })
        .then(res => {
            this.xdeasyData = res.data;
            this.error      = undefined;
        })
        .catch(err => {
            this.error = JSON.stringify(err);
            this.xdeasyData = null;
        });
    }

    // —— Generic input handler ——
    handleInputChange(event) {
        this[event.target.name] = event.target.value;
    }
}