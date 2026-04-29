/****************************************
 * @description Agentforce Action - Process Expense with Visit Lookup
 *              Supports 3 ways to find Visit:
 *              1. Direct Visit Id
 *              2. Visit Name (e.g. V-0001)
 *              3. Account Name → shows visits → user selects
 * Objects: TAA_Visit__c, TAA_Visit_Expense__c
 * @author  Mohammed
 * @date    04/2026
 ****************************************/
public with sharing class ProcessExpense {

    // ─────────────────────────────────────────────────────────────────────
    // Input Wrapper
    // ─────────────────────────────────────────────────────────────────────
    public class ExpenseRequest {

        @InvocableVariable(
            required    = false
            label       = 'Visit Id'
            description = 'Direct Salesforce Record ID of the Visit (TAA_Visit__c). Use this if the ID is already known.'
        )
        public Id visitId;

        @InvocableVariable(
            required    = false
            label       = 'Visit Name'
            description = 'Auto-number name of the Visit record such as V-0001 or V-0002. Use this when the user provides the visit name instead of the ID.'
        )
        public String visitName;

        @InvocableVariable(
            required    = false
            label       = 'Account Name'
            description = 'Name of the clinic or hospital such as Apollo Hospital or Fortis Malar. Use this when the user mentions the clinic name to find all visits for that account.'
        )
        public String accountName;

        @InvocableVariable(
            required    = false
            label       = 'Selected Visit Number'
            description = 'When multiple visits are returned for an account, the user selects one by entering a number (1, 2, 3...). Pass that number here to identify which visit to use.'
        )
        public Integer selectedVisitNumber;

        @InvocableVariable(
            required    = true
            label       = 'Expense Type'
            description = 'Category of the expense. Must be exactly one of: Business Meal, Travel/Fuel, Medical Samples, Marketing Collateral. Infer from user message — fuel or petrol or cab = Travel/Fuel, lunch or dinner or coffee = Business Meal, samples = Medical Samples, brochure or pamphlet = Marketing Collateral.'
        )
        public String expenseType;

        @InvocableVariable(
            required    = true
            label       = 'Amount'
            description = 'Numeric expense amount in INR. Extract the number from the user message. Example: 650 rupees or rs 650 = 650.'
        )
        public Decimal amount;

        @InvocableVariable(
            required    = false
            label       = 'Expense Date'
            description = 'Date the expense occurred in YYYY-MM-DD format. If not mentioned by the user, default to today.'
        )
        public Date expenseDate;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Output Wrapper
    // ─────────────────────────────────────────────────────────────────────
    public class ExpenseResponse {

        @InvocableVariable(
            label       = 'Success'
            description = 'True if expense was logged successfully or if visit list is returned. False if an error occurred.'
        )
        public Boolean success;

        @InvocableVariable(
            label       = 'Confirmation Message'
            description = 'Always show this message to the user. Contains confirmation of expense logged, list of visits to choose from, or error details.'
        )
        public String confirmationMessage;

        @InvocableVariable(
            label       = 'Expense Record Id'
            description = 'Salesforce ID of the newly created TAA_Visit_Expense__c record. Only populated when expense is successfully created.'
        )
        public String expenseRecordId;

        @InvocableVariable(
            label       = 'Needs Visit Selection'
            description = 'True when multiple visits were found for the account and the user needs to select one. When true, show the visit list and ask the user to pick a number.'
        )
        public Boolean needsVisitSelection;

        @InvocableVariable(
            label       = 'Visit Options Text'
            description = 'Formatted numbered list of visits for the user to choose from. Show this when needsVisitSelection is True.'
        )
        public String visitOptionsText;

        @InvocableVariable(
            label       = 'Resolved Visit Id'
            description = 'The Visit ID that was resolved from Visit Name or Account Name lookup. Can be reused in follow-up calls.'
        )
        public String resolvedVisitId;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Invocable Method
    // ─────────────────────────────────────────────────────────────────────
    @InvocableMethod(
        label       = 'Process Expense'
        description = 'Logs a Visit Expense for a sales executive after a physician visit. Can resolve the Visit record using a direct Visit ID, a Visit Name like V-0001, or an Account/clinic name. When an account name is provided, returns a list of visits for the user to choose from. Call this action whenever the user mentions any expense, cost, amount, travel charge, fuel, or meal related to a visit.'
    )
    public static List<ExpenseResponse> processExpense(List<ExpenseRequest> requests) {
        List<ExpenseResponse> responses = new List<ExpenseResponse>();

        for (ExpenseRequest req : requests) {
            responses.add(handleSingleRequest(req));
        }

        return responses;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Core Logic
    // ─────────────────────────────────────────────────────────────────────
    private static ExpenseResponse handleSingleRequest(ExpenseRequest req) {
        ExpenseResponse res = new ExpenseResponse();
        res.needsVisitSelection = false;

        // ── Validate expense fields ───────────────────────────────────────
        if (String.isBlank(req.expenseType)) {
            res.success             = false;
            res.confirmationMessage = 'What type of expense is this? '
                + 'Options: Business Meal, Travel/Fuel, Medical Samples, Marketing Collateral.';
            return res;
        }

        if (req.amount == null || req.amount <= 0) {
            res.success             = false;
            res.confirmationMessage = 'How much was the expense? Please share the amount.';
            return res;
        }

        // ── Resolve Visit ID ──────────────────────────────────────────────
        Id resolvedVisitId = null;

        // Path 1 — Direct Visit Id provided
        if (req.visitId != null) {
            resolvedVisitId = req.visitId;
        }

        // Path 2 — Visit Name provided (e.g. V-0001)
        else if (!String.isBlank(req.visitName)) {
            resolvedVisitId = resolveByVisitName(req.visitName, res);
            if (resolvedVisitId == null) return res; // error already set
        }

        // Path 3 — Account Name provided
        else if (!String.isBlank(req.accountName)) {
            // Sub-path 3a — User has already selected a visit number
            if (req.selectedVisitNumber != null) {
                resolvedVisitId = resolveByAccountAndSelection(
                    req.accountName, req.selectedVisitNumber, res
                );
                if (resolvedVisitId == null) return res;
            }
            // Sub-path 3b — Show visit list for user to choose
            else {
                return buildVisitSelectionResponse(req.accountName, res);
            }
        }

        // Path 4 — Nothing provided
        else {
            res.success             = false;
            res.confirmationMessage = 'Which visit is this expense for? '
                + 'You can tell me the Visit Name (like V-0001), '
                + 'the clinic name (like Apollo Hospital), '
                + 'or the Visit ID directly.';
            return res;
        }

        // ── Create the Expense Record ─────────────────────────────────────
        return createExpenseRecord(resolvedVisitId, req, res);
    }

    // ─────────────────────────────────────────────────────────────────────
    // Path 2 — Resolve Visit by Visit Name (Auto Number like V-0001)
    // ─────────────────────────────────────────────────────────────────────
    private static Id resolveByVisitName(String visitName, ExpenseResponse res) {
        List<TAA_Visit__c> visits = [
            SELECT Id, Name, Account__r.Name, Contact__r.Name,
                   Status__c, Visit_Date__c
            FROM   TAA_Visit__c
            WHERE  Name = :visitName.trim()
            WITH   USER_MODE
            LIMIT  1
        ];

        if (visits.isEmpty()) {
            res.success             = false;
            res.confirmationMessage = 'I could not find a visit with the name "'
                + visitName + '". Please check the visit name and try again. '
                + 'Visit names look like V-0001 or V-0002.';
            return null;
        }

        TAA_Visit__c visit = visits[0];
        res.resolvedVisitId = visit.Id;

        return visit.Id;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Path 3b — Build Visit Selection List from Account Name
    // ─────────────────────────────────────────────────────────────────────
    private static ExpenseResponse buildVisitSelectionResponse(
        String accountName, ExpenseResponse res
    ) {
        List<TAA_Visit__c> visits = [
            SELECT Id, Name, Contact__r.Name,
                   Status__c, Visit_Date__c, Visit_Type__c,
                   Actual_Date_Time__c
            FROM   TAA_Visit__c
            WHERE  Account__r.Name LIKE :('%' + accountName.trim() + '%')
            WITH   USER_MODE
            ORDER BY Actual_Date_Time__c DESC
            LIMIT  10
        ];

        if (visits.isEmpty()) {
            res.success             = false;
            res.needsVisitSelection = false;
            res.confirmationMessage = 'I could not find any visits for "'
                + accountName + '". Please check the clinic name and try again.';
            return res;
        }

        // Build numbered list
        String optionsList = 'I found ' + visits.size()
            + ' visit(s) for ' + accountName + ':\n\n';

        for (Integer i = 0; i < visits.size(); i++) {
            TAA_Visit__c v = visits[i];
            String contactName = v.Contact__r != null ? v.Contact__r.Name : 'No Contact';
            String visitDate   = v.Actual_Date_Time__c != null
                ? v.Actual_Date_Time__c.format()
                : (v.Visit_Date__c != null ? v.Visit_Date__c.format() : 'No Date');
            String status      = v.Status__c != null ? v.Status__c : 'Unknown';
            String visitType   = v.Visit_Type__c != null ? v.Visit_Type__c : '';

            optionsList += (i + 1) + '. ' + v.Name
                + ' | Dr. ' + contactName
                + ' | ' + visitDate
                + ' | ' + status
                + (String.isBlank(visitType) ? '' : ' | ' + visitType)
                + '\n';
        }

        optionsList += '\nPlease reply with the number of the visit '
            + 'you want to log the expense against (e.g. reply "1" or "2").';

        res.success             = true;
        res.needsVisitSelection = true;
        res.visitOptionsText    = optionsList;
        res.confirmationMessage = optionsList;

        return res;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Path 3a — Resolve Visit by Account Name + User Selection Number
    // ─────────────────────────────────────────────────────────────────────
    private static Id resolveByAccountAndSelection(
        String accountName, Integer selectedNumber, ExpenseResponse res
    ) {
        List<TAA_Visit__c> visits = [
            SELECT Id, Name, Contact__r.Name,
                   Status__c, Actual_Date_Time__c
            FROM   TAA_Visit__c
            WHERE  Account__r.Name LIKE :('%' + accountName.trim() + '%')
            WITH   USER_MODE
            ORDER BY Actual_Date_Time__c DESC
            LIMIT  10
        ];

        if (visits.isEmpty()) {
            res.success             = false;
            res.confirmationMessage = 'Could not find visits for "'
                + accountName + '". Please try again with the clinic name.';
            return null;
        }

        if (selectedNumber < 1 || selectedNumber > visits.size()) {
            res.success             = false;
            res.confirmationMessage = 'Please select a number between 1 and '
                + visits.size() + '.';
            return null;
        }

        TAA_Visit__c selected = visits[selectedNumber - 1];
        res.resolvedVisitId = selected.Id;

        return selected.Id;
    }

    // ─────────────────────────────────────────────────────────────────────
    // Create TAA_Visit_Expense__c Record
    // ─────────────────────────────────────────────────────────────────────
    private static ExpenseResponse createExpenseRecord(
        Id visitId, ExpenseRequest req, ExpenseResponse res
    ) {
        // Verify Visit exists and get its name for confirmation message
        List<TAA_Visit__c> visitList = [
            SELECT Id, Name, Account__r.Name, Contact__r.Name
            FROM   TAA_Visit__c
            WHERE  Id = :visitId
            WITH   USER_MODE
            LIMIT  1
        ];

        if (visitList.isEmpty()) {
            res.success             = false;
            res.confirmationMessage = 'Visit record not found. '
                + 'Please provide a valid Visit ID or Name.';
            return res;
        }

        TAA_Visit__c visit       = visitList[0];
        String       accountName = visit.Account__r != null
            ? visit.Account__r.Name : '';
        String       doctorName  = visit.Contact__r != null
            ? visit.Contact__r.Name : '';

        // Build expense record using exact field API names
        TAA_Visit_Expense__c expense = new TAA_Visit_Expense__c(
            Visit__c        = visitId,
            Expense_Type__c = req.expenseType,
            Amount__c       = req.amount,
            Expense_Date__c = req.expenseDate != null ? req.expenseDate : Date.today(),
            Name = req.expenseType + ' - ' + String.valueOf(req.amount.setScale(0))
        );

        Database.SaveResult result = Database.insert(expense, false);

        if (result.isSuccess()) {
            res.success         = true;
            res.expenseRecordId = result.getId();
            res.confirmationMessage =
                '✅ Expense logged successfully!\n'
                + '• Visit       : ' + visit.Name + '\n'
                + (String.isBlank(accountName) ? '' : '• Clinic       : ' + accountName + '\n')
                + (String.isBlank(doctorName)  ? '' : '• Doctor       : Dr. ' + doctorName + '\n')
                + '• Expense Type: ' + req.expenseType + '\n'
                + '• Amount      : ₹' + req.amount.setScale(0) + '\n'
                + '• Date        : ' + expense.Expense_Date__c.format() + '\n'
                + 'The expense is saved and ready for approval.';
        } else {
            res.success             = false;
            res.confirmationMessage = 'Failed to log the expense. Error: '
                + result.getErrors()[0].getMessage()
                + '. Please try again.';
        }

        return res;
    }
}