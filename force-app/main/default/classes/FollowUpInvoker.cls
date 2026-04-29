public with sharing class FollowUpInvoker {

    public class Input {
        @InvocableVariable(required=true)
        public Id recordId;

        @InvocableVariable(required=true)
        public String summary;
    }

    @InvocableMethod(label='Generate Follow Up Task')
    public static void invoke(List<Input> inputs) {

        List<FollowUpTaskService.InputWrapper> wrapped = new List<FollowUpTaskService.InputWrapper>();

        for (Input i : inputs) {
            FollowUpTaskService.InputWrapper w = new FollowUpTaskService.InputWrapper();
            w.recordId = i.recordId;
            w.summary = i.summary;
            wrapped.add(w);
        }

        FollowUpTaskService.process(wrapped);
    }
}