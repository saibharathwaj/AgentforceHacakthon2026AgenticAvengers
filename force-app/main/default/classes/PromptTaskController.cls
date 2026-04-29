public with sharing class PromptTaskController {
    
    @InvocableMethod(label='Process Prompt Response')
    public static void processResponse(List<PromptInput> inputs){
        String strSummary='';
        String strVisitId='';
        List<TaskWrapper> lstTaskWrapper= new List<TaskWrapper>();
        List<Task> lstTask=new List<Task>();
        List<TAA_Visit_Detail__c> lstVisitDetail=new List<TAA_Visit_Detail__c>();
        try{
            for(PromptInput input: inputs){
                String aiResponse=input.promptText;
                System.debug('aiResponse:::'+aiResponse);
                PromptInnerSeg promptInner=(PromptInnerSeg)JSON.deserialize(aiResponse, PromptInnerSeg.class);
                System.debug('promptInner:::'+promptInner);
                strSummary=promptInner.summary;
                strVisitId=promptInner.visitId;
                lstTaskWrapper=promptInner.followUps;
            }
            System.debug('lstTaskWrapper:::'+lstTaskWrapper);
            for(TAA_Visit_Detail__c objVisitDetail: [Select Id, Summary__c from TAA_Visit_Detail__c where Visit__c=:strVisitId LIMIT 1]){
                objVisitDetail.Summary__c=strSummary;
                lstVisitDetail.add(objVisitDetail);
            }
            System.debug('lstVisitDetail:::'+lstVisitDetail);
            if(!lstVisitDetail.isempty()){
                update lstVisitDetail;
            }
            
            if(!lstTaskWrapper.isempty()){
                for(TaskWrapper objTaskWrapper:lstTaskWrapper){
                    Task taskObj = new Task();
                    taskObj.Visit_Detail__c=lstVisitDetail[0].Id;
                    taskObj.Subject=objTaskWrapper.task;
                    taskObj.priority=objTaskWrapper.priority;
                    taskObj.Status='Not Started';
                    taskObj.Description=objTaskWrapper.category;
                    lstTask.add(taskObj);
                }            	    
            }
            System.debug('lstTask:::'+lstTask);
            if(!lstTask.isEmpty()){
                insert lstTask;
            }
            
            
            
        }catch(Exception ex){
            System.debug('Ex:::'+ex);
        }
    }
    
    public class PromptInput{
        @InvocableVariable(required=true)
        public String promptText;
        
    }
    
    public class PromptInnerSeg{
        
        public string summary{get;set;}
        public String visitId {get;set;}
        public List<TaskWrapper> followUps {get;set;}
    }
    
    public class TaskWrapper{
        public String task;
        public String category;
        public String priority;
        public String dueInDays;
    }
    
    
}