/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-27-2026
 * @last modified by  : Sai Bharathwaj S
**/
import { LightningElement, api, track } from 'lwc';
import fetchVisitDetails from '@salesforce/apex/VisitController.fetchVisitDetails';

export default class Og_visitDetails extends LightningElement {
    //@api visitId;
    @api visitId;
    aiSummary;
    @track visitDetails;
    dblExpenseAmount;
    @track visitDetailsId;
    @track lstTasks=[];
    
    /*
    Write Apex method to fetch the visit details and AI summary based on the visitId and 
    call it in connectedCallback. Store the results in visit and aiSummary properties and 
    display them in the template.
    */

    /*Since apex class needs to make, I will hardcode and see how this behave */

    connectedCallback(){
        /*Post Apex call, this should be removed */
        console.log('visit detail each:::', this.visitId);
        fetchVisitDetails({strVisitId:this.visitId})
        .then(result=>{
            let visitResult=result;
            this.visitDetails=visitResult.objVisitDetails;
            this.dblExpenseAmount=visitResult.dblExpenseAmount;
            this.visitDetailsId=visitResult.objVisitDetails.Id;
            this.aiSummary=visitResult.objVisitDetails.Summary__c;
            this.lstTasks=visitResult.lstTasks;
            console.log('this.lstTasks:::', JSON.stringify(this.lstTasks));
            console.log('this.visitDetailsId::',this.visitDetailsId);
        })
        .catch(error=>{

        });
        
    }

        handleBack(){
         this.dispatchEvent(new CustomEvent('back', {
            detail: ''
        }));
        }   
}