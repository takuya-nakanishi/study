/**
 * 取引先名から未解決のケースを引き、エージェントが読める文字列で返す(デモ用)。
 */
public with sharing class SupportOpsGetOpenCases {
    @InvocableMethod(
        label='Get Open Cases By Account'
        description='Returns unresolved cases (not closed) for the given account name, newest first.'
    )
    public static List<Response> getOpenCases(List<Request> requests) {
        String keyword = '%' + requests[0].accountName.trim() + '%';
        List<Account> accounts = [
            SELECT Id, Name FROM Account WHERE Name LIKE :keyword ORDER BY Name LIMIT 5
        ];
        Response res = new Response();
        if (accounts.isEmpty()) {
            res.found = false;
            res.casesText = 'No account matched: ' + requests[0].accountName;
            return new List<Response>{ res };
        }
        Set<Id> accountIds = new Map<Id, Account>(accounts).keySet();
        List<Case> cases = [
            SELECT CaseNumber, Subject, Status, Priority, Origin, CreatedDate, Description, Account.Name
            FROM Case
            WHERE AccountId IN :accountIds AND IsClosed = false
            ORDER BY CreatedDate DESC
            LIMIT 20
        ];
        res.found = true;
        res.openCaseCount = cases.size();
        List<String> lines = new List<String>();
        for (Case c : cases) {
            Integer ageDays = c.CreatedDate.date().daysBetween(Date.today());
            lines.add(
                'CaseNumber=' + c.CaseNumber +
                ' | Account=' + c.Account.Name +
                ' | Subject=' + c.Subject +
                ' | Status=' + c.Status +
                ' | Priority=' + c.Priority +
                ' | AgeDays=' + ageDays +
                ' | Description=' + (c.Description == null ? '' : c.Description.abbreviate(300))
            );
        }
        res.casesText = lines.isEmpty() ? 'No open cases.' : String.join(lines, '\n');
        return new List<Response>{ res };
    }

    public class Request {
        @InvocableVariable(required=true label='Account Name' description='Account name or part of it, as the user said it.')
        public String accountName;
    }

    public class Response {
        @InvocableVariable(label='Found' description='True when at least one account matched.')
        public Boolean found;
        @InvocableVariable(label='Open Case Count' description='Number of unresolved cases.')
        public Integer openCaseCount;
        @InvocableVariable(label='Cases Text' description='One line per unresolved case.')
        public String casesText;
    }
}