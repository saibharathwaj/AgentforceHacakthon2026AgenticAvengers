/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-26-2026
 * @last modified by  : Sai Bharathwaj S
**/
import { LightningElement, api, track } from 'lwc';

export default class Og_visitList extends LightningElement {
    @api visits;

    connectedCallback(){
        const currentDate = new Date();
        console.log('currentDate', currentDate);
    }

    selectVisit(event){
        console.log('selectedVisit::');
         const visitId = event.currentTarget.dataset.id;
         console.log('visitId:::',visitId);
        
        this.dispatchEvent(new CustomEvent('selectvisit', {
            detail: visitId
        }));
        console.log('End');
    }

}