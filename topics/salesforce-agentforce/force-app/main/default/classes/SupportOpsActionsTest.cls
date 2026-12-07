@IsTest
private class SupportOpsActionsTest {
    @TestSetup
    static void setup() {
        Account a = new Account(Name = 'テスト商事');
        insert a;
        insert new Case(AccountId = a.Id, Subject = '空調が止まった', Status = 'New', Priority = 'High');
    }

    @IsTest
    static void getOpenCasesFindsCase() {
        SupportOpsGetOpenCases.Request req = new SupportOpsGetOpenCases.Request();
        req.accountName = 'テスト';
        SupportOpsGetOpenCases.Response res = SupportOpsGetOpenCases.getOpenCases(new List<SupportOpsGetOpenCases.Request>{ req })[0];
        Assert.isTrue(res.found);
        Assert.areEqual(1, res.openCaseCount);
    }

    @IsTest
    static void getOpenCasesNoAccount() {
        SupportOpsGetOpenCases.Request req = new SupportOpsGetOpenCases.Request();
        req.accountName = '存在しない';
        Assert.isFalse(SupportOpsGetOpenCases.getOpenCases(new List<SupportOpsGetOpenCases.Request>{ req })[0].found);
    }

    @IsTest
    static void createTaskForCase() {
        Case c = [SELECT CaseNumber FROM Case LIMIT 1];
        SupportOpsCreateFollowUpTask.Request req = new SupportOpsCreateFollowUpTask.Request();
        req.caseNumber = c.CaseNumber;
        req.subject = '部品の在庫を確認する';
        SupportOpsCreateFollowUpTask.Response res = SupportOpsCreateFollowUpTask.createTask(new List<SupportOpsCreateFollowUpTask.Request>{ req })[0];
        Assert.isTrue(res.success);
        Assert.areEqual(1, [SELECT COUNT() FROM Task]);
    }

    @IsTest
    static void createTaskUnknownCase() {
        SupportOpsCreateFollowUpTask.Request req = new SupportOpsCreateFollowUpTask.Request();
        req.caseNumber = '99999999';
        req.subject = 'x';
        Assert.isFalse(SupportOpsCreateFollowUpTask.createTask(new List<SupportOpsCreateFollowUpTask.Request>{ req })[0].success);
    }
}
