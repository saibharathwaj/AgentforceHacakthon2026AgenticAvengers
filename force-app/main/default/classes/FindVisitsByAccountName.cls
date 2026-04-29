public with sharing class FindVisitsByAccountName {

    public class Request {
        @InvocableVariable(required=true)
        public String inputText;
    }

    public class Response {
        @InvocableVariable
        public String message;
    }

    @InvocableMethod(label='Find Visits by Account Name')
    public static List<Response> findVisits(List<Request> requests) {

        List<Response> responses = new List<Response>();

        for (Request req : requests) {

            String text = req.inputText != null ? req.inputText.toLowerCase() : '';

            String accountName;

            if (text.contains('for')) {
                accountName = text.substringAfter('for').trim();
            } else {
                accountName = text.trim();
            }

            // Clean unwanted words
            accountName = accountName.replace('taxi','')
                                     .replace('food','')
                                     .replace('fuel','')
                                     .replace('lunch','')
                                     .replaceAll('\\d+', '')
                                     .trim();

            System.debug('Account Name: ' + accountName);

            // 🔹 Step 1: Find Account
            List<Account> accs = [
                SELECT Id, Name
                FROM Account
                WHERE Name LIKE :('%' + accountName + '%')
                LIMIT 1
            ];

            Response res = new Response();

            if (accs.isEmpty()) {
                res.message = 'No Account found with name: ' + accountName;
                responses.add(res);
                continue;
            }

            Account acc = accs[0];

            // 🔹 Step 2: Find Visits
            List<Visit> visits = [
                SELECT Id, Name
                FROM Visit
                WHERE AccountId = :acc.Id
                LIMIT 5
            ];

            if (visits.isEmpty()) {
                res.message = 'No visits found for account: ' + acc.Name;
            } else {
                String msg = 'Select a Visit:\n';

                for (Visit v : visits) {
                    msg += v.Name + '\n';
                }

                res.message = msg;
            }

            responses.add(res);
        }

        return responses;
    }
}