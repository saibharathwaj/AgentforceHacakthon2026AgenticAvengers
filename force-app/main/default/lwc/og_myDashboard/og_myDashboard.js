/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-26-2026
 * @last modified by  : Sai Bharathwaj S
**/
import { LightningElement, wire } from 'lwc';
import {getRecord, getFieldValue} from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import NAME_FIELD from '@salesforce/schema/User.Name';

export default class Og_myDashboard extends LightningElement {
    @wire(getRecord, { recordId: USER_ID, fields: [NAME_FIELD] })
    user;

    get userName(){
        return getFieldValue(this.user.data, NAME_FIELD);
    }
}