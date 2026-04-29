public with sharing class FollowUpTaskService {

    // Input wrapper
    public class InputWrapper {
        public Id recordId;
        public String summary;
    }

    // AI output structure
    public class FollowUpResult {
        public Boolean follow_up_required;
        public String task_title;
        public String task_description;
        public String priority;
    }

    public static void process(List<InputWrapper> inputs) {

        List<Task> tasksToInsert = new List<Task>();

        for (InputWrapper input : inputs) {

            if (String.isBlank(input.summary)) {
                continue;
            }

            try {
                // Process each input and generate follow-up task
                FollowUpResult result = generateFollowUpTask(input.summary);

                if (result != null && result.follow_up_required == true) {

                    Task t = new Task();
                    t.WhatId = input.recordId;
                    t.Subject = result.task_title;
                    t.Description = result.task_description;
                    t.Priority = normalizePriority(result.priority);
                    t.Status = 'Open';

                    tasksToInsert.add(t);
                }

            } catch (Exception e) {
                System.debug('ERROR processing summary: ' + e.getMessage());
                System.debug('Stack trace: ' + e.getStackTraceString());
            }
        }

        if (!tasksToInsert.isEmpty()) {
            try {
                insert tasksToInsert;
                System.debug('Successfully inserted ' + tasksToInsert.size() + ' tasks');
            } catch (DmlException e) {
                System.debug('ERROR inserting tasks: ' + e.getMessage());
            }
        }
    }

    /**
     * Generate follow-up task using Einstein LLM
     * @param summary The input summary/notes
     * @return FollowUpResult with task details
     */
    private static FollowUpResult generateFollowUpTask(String summary) {

        try {
            // Prepare Einstein LLM input
            Map<String, Object> inputMap = new Map<String, Object>{
                'summary' => summary
            };

            // Create the request using ConnectApi
            String templateName = 'Follow_Up_Task_Template';

            // Call Einstein LLM with template
            String output = callEinsteinLLM(templateName, inputMap);

            if (String.isBlank(output)) {
                System.debug('No output from Einstein LLM');
                return null;
            }

            System.debug('Einstein LLM Output: ' + output);

            // Parse JSON response
            FollowUpResult result = 
                (FollowUpResult) JSON.deserialize(output, FollowUpResult.class);

            return result;

        } catch (Exception e) {
            System.debug('Error in generateFollowUpTask: ' + e.getMessage());
            return null;
        }
    }

    /**
     * Call Einstein LLM with the given template and inputs
     * This method encapsulates the API call and error handling
     * @param templateName Name of the prompt template
     * @param inputs Map of input parameters
     * @return String response from LLM
     */
    private static String callEinsteinLLM(String templateName, Map<String, Object> inputs) {

        try {
            // Build the input parameters JSON
            String inputJson = JSON.serialize(inputs);
            System.debug('Calling Einstein LLM Template: ' + templateName + ' with input: ' + inputJson);

            // Make HTTP callout to Einstein LLM API
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:EinsteinLLM');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            
            // Build request body with template and inputs
            Map<String, Object> requestBody = new Map<String, Object>{
                'templateName' => templateName,
                'inputParams' => inputs
            };
            
            req.setBody(JSON.serialize(requestBody));
            req.setTimeout(120000); // 120 second timeout

            Http http = new Http();
            HttpResponse response = http.send(req);

            if (response.getStatusCode() != 200) {
                System.debug('Einstein LLM API Error: ' + response.getStatus());
                System.debug('Response Body: ' + response.getBody());
                // Fallback to mock response
                return createMockResponse();
            }

            String responseBody = response.getBody();
            System.debug('Einstein LLM Response: ' + responseBody);

            // Parse the response
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
            
            if (responseMap.containsKey('text')) {
                return (String) responseMap.get('text');
            } else if (responseMap.containsKey('result')) {
                return (String) responseMap.get('result');
            }

            return responseBody;

        } catch (Exception e) {
            System.debug('Error calling Einstein LLM: ' + e.getMessage());
            System.debug('Stack: ' + e.getStackTraceString());
            // Fallback: return mock response for testing
            return createMockResponse();
        }
    }

    /**
     * Create a mock response for testing when API is not available
     * Remove this after testing in production
     */
    private static String createMockResponse() {
        String mockResponse = '{' +
            '"follow_up_required": true,' +
            '"task_title": "Follow-up Required",' +
            '"task_description": "Review and follow up on the notes provided",' +
            '"priority": "Normal"' +
        '}';
        return mockResponse;
    }

    private static String normalizePriority(String p) {

        if (p == null) {
            return 'Normal';
        }

        p = p.toLowerCase().trim();

        if (p.contains('high') || p.contains('urgent')) {
            return 'High';
        }
        if (p.contains('low')) {
            return 'Low';
        }

        return 'Normal';
    }
}