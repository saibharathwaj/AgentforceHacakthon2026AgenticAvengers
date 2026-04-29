/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-26-2026
 * @last modified by  : Sai Bharathwaj S
**/
import { LightningElement, track } from 'lwc';
import retrieveVisits from '@salesforce/apex/VisitController.retrieveVisitInformation';
import USER_ID from '@salesforce/user/Id';
export default class Og_visitContainer extends LightningElement {
    @track visits;
    @track selectedVisitId;
    @track isListView=true;
    @track isDetailView=false;
    scrollPosition=0;
     todayDate;
     @track error;
    @track userId;
    @track showList=false;

    /*fetch the visit from wired method */

    connectedCallback(){
        this.userId = USER_ID;
        const currentDate = new Date();
        
        const yyyy = currentDate.getFullYear();
        const mm = String(currentDate.getMonth() + 1).padStart(2, '0'); // Months are 0-indexed
        const dd = String(currentDate.getDate()).padStart(2, '0');
        this.todayDate = new Date().toISOString().slice(0, 10);
        console.log('currentDate container', this.todayDate);
        this.handleVisit();
        /*this.visits=[{
            Id:1,
            name: 'Dr. Mehta Meeting for New Equipment Discussion',
            visitTime: '15 Apr 2026 10:30 AM',
            notes: 'Discussed the new medical equipment requirements and potential solutions. Dr. Mehta is interested in exploring our latest offerings and has requested a follow-up meeting next week to review proposals.',
            expenseAmount: '$500',
        },
        {
            Id:2,
            name: 'Client Visit - ABC Corp',
            visitTime: '15 Apr 2026 2:00 PM',
            notes: 'Met with ABC Corp to discuss their current challenges and how our solutions can help. They are particularly interested in our data analytics capabilities and have requested a demo for their team.',
            expenseAmount: '$300'
        }
        ];*/
    }


    handleVisit(){
       const ipValue={userId:this.userId,dtVisitDate:this.todayDate};
       console.log('ipValue::',ipValue);
       retrieveVisits({strInputJson: JSON.stringify(ipValue)})
       .then(result =>{
            this.visits = result;
            console.log('results:::', JSON.stringify(result));
            if(result && result.length>0){
                this.showList=true;
            }else{
                this.showList=false;
            }
       })
       .catch(error=>{
        this.error=error;
       });
    }

    handleSelect(event){
        this.scrollPosition = window.scrollY;

        this.selectedVisitId = event.detail;
        console.log('selected Visit From Container:::', event.detail);
        console.log('selected Visit Id::', this.selectedVisitId);
        this.isListView = false;
        this.isDetailView = true;
    }

    handleBack(){
         this.isDetailView = false;
         this.isListView = true;
          // restore scroll
        setTimeout(() => {
            window.scrollTo(0, this.scrollPosition);
        }, 50);
    }


    handleDateChange(event){
        const selectedDate=event.target.value;
        console.log('selectedDate::',selectedDate);
        this.todayDate=selectedDate;
        this.handleVisit();
    }
}