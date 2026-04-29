/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-27-2026
 * @last modified by  : Sai Bharathwaj S
**/
public with sharing class VisitController {
    
    public with sharing class VisitOutputWrapper{
        @AuraEnabled public String visitId {get;set;}
        @AuraEnabled public String visitName {get;set;}
        @AuraEnabled public String strVisitPlannedDateTime {get;set;}
        @AuraEnabled public String strDescription {get;set;}
        @AuraEnabled public Double dblExpenseAmount {get;set;}
        @AuraEnabled public TAA_Visit_Detail__c visitDetails {get;set;}
        @AuraEnabled public List<TAA_Visit_Expense__c> lstVisitExpense {get;set;}
    }
    
    public with sharing class VisitInputWrapper{
        @AuraEnabled public String userId {get;set;}
        @AuraEnabled public Date dtVisitDate {get;set;}
    }
    
    
    @AuraEnabled
    public static List<VisitOutputWrapper> retrieveVisitInformation(String strInputJson){
        List<VisitOutputWrapper> lstOpWrapper=new List<VisitOutputWrapper>();
        Map<Id, TAA_Visit__c> mapVisit=new Map<Id, TAA_Visit__c>();
        List<Id> lstVisitId=new List<Id>();
        List<TAA_Visit__c> lstVisit=new List<TAA_Visit__c>();
        Map<Id, TAA_Visit_Detail__c> mapVisitDetails=new Map<Id, TAA_Visit_Detail__c>();
        Map<Id, List<TAA_Visit_Expense__c>> mapVisitExpense=new Map<Id, List<TAA_Visit_Expense__c>>();
        try{
            VisitInputWrapper inpWrapper=(VisitInputWrapper) JSON.deserialize(strInputJson, VisitInputWrapper.class);
            String strUserId=inpWrapper.userId;
            Date dtVisitDate=inpWrapper.dtVisitDate;
            
            //Fetching Visit Object
            for(TAA_Visit__c objVisit: [Select Id, Name, Account__r.Name, Actual_Date_Time__c, Assigned_Sales_Rep__c, Assigned_Sales_Rep__r.Name, Contact__c, Contact__r.Name, Sentiment_Score__c, Status__c, Summary__c, Visit_Date__c, Visit_Priority__c, Visit_Type__c from TAA_Visit__c where Assigned_Sales_Rep__c=:strUserId and Visit_Date__c=:dtVisitDate LIMIT 50000]){
                mapVisit.put(objVisit.Id, objVisit);
                lstVisitId.add(objVisit.Id);
                lstVisit.add(objVisit);
            }
            
            //Fetching VisitDetails
            if(!lstVisitId.isEmpty()){
                for(TAA_Visit_Detail__c objVisitDetail: [Select Id, Name, Actual_Value__c, Notes__c, Topic__c, Visit__c, Visit__r.Name, Visit_Detail_Type__c from TAA_Visit_Detail__c where Visit__c=:lstVisitId LIMIT 50000]){
                    mapVisitDetails.put(objVisitDetail.Visit__c, objVisitDetail);
                }
            }
            
            //Fetching Expense
            if(!lstVisitId.isEmpty()){
                for(TAA_Visit_Expense__c objExpense: [Select Id, Name, Amount__c, Expense_Date__c, Expense_Type__c, Visit__c from TAA_Visit_Expense__c where Visit__c=:lstVisitId LIMIT 50000]){
                    if(!mapVisitExpense.containsKey(objExpense.Visit__c)){
                        List<TAA_Visit_Expense__c> lstExpense=new List<TAA_Visit_Expense__c>();
                        lstExpense.add(objExpense);
                        mapVisitExpense.put(objExpense.Visit__c, lstExpense);
                    }else{
                        List<TAA_Visit_Expense__c> lstExpense=mapVisitExpense.get(objExpense.Visit__c);
                        lstExpense.add(objExpense);
                        mapVisitExpense.put(objExpense.Visit__c, lstExpense);
                    }
                }
            }
            
            if(!lstVisit.isEmpty()){
                for(TAA_Visit__c objVisit: lstVisit){
                    VisitOutputWrapper opWrapper=new VisitOutputWrapper();
                    opWrapper.visitId=objVisit.Id;
                    opWrapper.visitName=objVisit.Account__r.Name+ '-'+objVisit.Contact__r.Name;
                    DateTime dtDateTime=objVisit.Actual_Date_Time__c;
                    opWrapper.strVisitPlannedDateTime=dtDateTime.format('yyyy-MM-dd HH:mm:ss');
                    opWrapper.strDescription=objVisit.Summary__c;
                    opWrapper.visitDetails=(mapVisitDetails !=null && mapVisitDetails.containsKey(objVisit.Id)?mapVisitDetails.get(objVisit.Id):null);
                    if(mapVisitExpense !=null && mapVisitExpense.containsKey(objVisit.Id)){
                        List<TAA_Visit_Expense__c> lstExpense=mapVisitExpense.get(objVisit.Id);
                        Double dblAmount=0;
                        for(TAA_Visit_Expense__c objExp:lstExpense){
                            dblAmount+=objExp.Amount__c;
                        }
                        opWrapper.dblExpenseAmount=dblAmount;
                        opWrapper.lstVisitExpense=lstExpense;
                    }
                    lstOpWrapper.add(opWrapper);
                }
            }
         }catch(Exception ex){
            System.debug('Exception ex:::'+ex);
        }
        System.debug('lstOpWrapper:::'+lstOpWrapper);
        return lstOpWrapper;
    }
    
    
    @AuraEnabled
    public static VisitDetailsWrapper fetchVisitDetails(String strVisitId){
        VisitDetailsWrapper objWrapper= new VisitDetailsWrapper();
        TAA_Visit_Detail__c objVisitDetails=new TAA_Visit_Detail__c();
        Map<Id, List<TAA_Visit_Expense__c>> mapVisitExpense=new Map<Id, List<TAA_Visit_Expense__c>>();
        try{
            if(strVisitId !=null){
                objWrapper.objVisitDetails=[Select Id, Name, Visit__c, Summary__c,Visit__r.Visit_Date__c, Visit_Detail_Type__c,
                                            Topic__c, Notes__c from TAA_Visit_Detail__c where Visit__c=:strVisitId LIMIT 1];
                for(TAA_Visit_Expense__c objExpense: [Select Id, Name, Amount__c, Expense_Date__c, Expense_Type__c, Visit__c from TAA_Visit_Expense__c where Visit__c=:strVisitId LIMIT 50000]){
                    if(!mapVisitExpense.containsKey(objExpense.Visit__c)){
                        List<TAA_Visit_Expense__c> lstExpense=new List<TAA_Visit_Expense__c>();
                        lstExpense.add(objExpense);
                        mapVisitExpense.put(objExpense.Visit__c, lstExpense);
                    }else{
                        List<TAA_Visit_Expense__c> lstExpense=mapVisitExpense.get(objExpense.Visit__c);
                        lstExpense.add(objExpense);
                        mapVisitExpense.put(objExpense.Visit__c, lstExpense);
                    }
                }
                if(mapVisitExpense !=null && mapVisitExpense.containsKey(strVisitId)){
                    List<TAA_Visit_Expense__c> lstExpense=mapVisitExpense.get(strVisitId);
                    Double dblAmount=0;
                    for(TAA_Visit_Expense__c objExp:lstExpense){
                        dblAmount+=objExp.Amount__c;
                    }
                    objWrapper.dblExpenseAmount=dblAmount;
                }

                List<Task> lstTaskDetails=[Select Id, Subject, Description, Priority from Task where Visit_Detail__c=:objWrapper.objVisitDetails.Id LIMIT 10];
                objWrapper.lstTasks=lstTaskDetails;
            } 
        }catch(Exception ex){
            System.debug('Exception::ex::'+ex);
        }
        return objWrapper;
    }
    
    public with sharing class VisitDetailsWrapper{
        @AuraEnabled public TAA_Visit_Detail__c objVisitDetails;
        @AuraEnabled public Double dblExpenseAmount;
        @AuraEnabled public List<Task> lstTasks;
    }
}