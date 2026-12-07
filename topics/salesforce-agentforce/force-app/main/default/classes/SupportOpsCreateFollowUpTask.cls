/**
 * ケース番号に紐づくフォローアップの ToDo を作る(デモ用)。
 */
public with sharing class SupportOpsCreateFollowUpTask {
    @InvocableMethod(
        label='Create Follow-up Task For Case'
        description='Creates a follow-up Task related to the case, assigned to the current user.'
    )
    public static List<Response> createTask(List<Request> requests) {
        Request req = requests[0];
        Response res = new Response();
        List<Case> cases = [SELECT Id, CaseNumber, Subject FROM Case WHERE CaseNumber = :req.caseNumber.trim() LIMIT 1];
        if (cases.isEmpty()) {
            res.success = false;
            res.message = 'Case not found: ' + req.caseNumber;
            return new List<Response>{ res };
        }
        Task t = new Task(
            WhatId = cases[0].Id,
            OwnerId = UserInfo.getUserId(),
            Subject = req.subject.abbreviate(255),
            ActivityDate = req.dueDate == null ? Date.today().addDays(1) : req.dueDate,
            Status = 'Not Started',
            Priority = 'Normal'
        );
        insert t;
        res.success = true;
        res.taskId = t.Id;
        res.message = 'Created task "' + t.Subject + '" due ' + String.valueOf(t.ActivityDate) + ' for case ' + cases[0].CaseNumber;
        return new List<Response>{ res };
    }

    public class Request {
        @InvocableVariable(required=true label='Case Number' description='Case number such as 00001001.')
        public String caseNumber;
        @InvocableVariable(required=true label='Subject' description='What to do, in one line.')
        public String subject;
        @InvocableVariable(label='Due Date' description='Due date in yyyy-MM-dd. Defaults to tomorrow.')
        public Date dueDate;
    }

    public class Response {
        @InvocableVariable(label='Success' description='True when the task was created.')
        public Boolean success;
        @InvocableVariable(label='Task Id' description='Id of the created task.')
        public String taskId;
        @InvocableVariable(label='Message' description='Result message.')
        public String message;
    }
}