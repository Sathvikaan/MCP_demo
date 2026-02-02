/**
 * @description Unit tests for OpportunityCreator invocable class.
 * Validates happy path, partial failures, and input validation.
 */
@IsTest
private class OpportunityCreator_Test {
    @TestSetup
    static void setupData() {
        // Minimal Account to relate Opportunities
        Account acc = new Account(Name = 'Test Account');
        insert acc;
    }

    private static OpportunityCreator.Request makeReq(String name, String stage, Date closeDt, Id accountId, Decimal amount) {
        OpportunityCreator.Request r = new OpportunityCreator.Request();
        r.name = name;
        r.stageName = stage;
        r.closeDate = closeDt;
        r.accountId = accountId;
        r.amount = amount;
        return r;
    }

    @IsTest
    static void test_HappyPath_Single() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        List<OpportunityCreator.Request> reqs = new List<OpportunityCreator.Request>{
            makeReq('Opp A', 'Prospecting', Date.today().addDays(10), acc.Id, 1000)
        };

        Test.startTest();
        List<OpportunityCreator.Response> res = OpportunityCreator.create(reqs);
        Test.stopTest();

        System.assertEquals(1, res.size(), 'One response expected');
        System.assertEquals(true, res[0].success, 'Should create successfully');
        System.assertNotEquals(null, res[0].id, 'Created Id should be returned');

        Opportunity created = [SELECT Id, Name, StageName, CloseDate, Amount, AccountId FROM Opportunity WHERE Id = :res[0].id];
        System.assertEquals('Opp A', created.Name);
        System.assertEquals('Prospecting', created.StageName);
        System.assertEquals(Date.today().addDays(10), created.CloseDate);
        System.assertEquals(1000, created.Amount);
        System.assertEquals(acc.Id, created.AccountId);
    }

    @IsTest
    static void test_Bulk_Multiple_With_PartialFailure() {
        Account acc = [SELECT Id FROM Account LIMIT 1];

        // Valid, Missing Name, Missing CloseDate, Valid
        List<OpportunityCreator.Request> reqs = new List<OpportunityCreator.Request>{
            makeReq('Opp 1', 'Prospecting', Date.today().addDays(5), acc.Id, 500),
            makeReq(null, 'Prospecting', Date.today().addDays(7), acc.Id, 700), // invalid: missing name
            makeReq('Opp 3', 'Prospecting', null, acc.Id, 300),                  // invalid: missing close date
            makeReq('Opp 4', 'Prospecting', Date.today().addDays(9), acc.Id, 900)
        };

        Test.startTest();
        List<OpportunityCreator.Response> res = OpportunityCreator.create(reqs);
        Test.stopTest();

        System.assertEquals(4, res.size(), 'Four responses expected');

        // 1 valid
        System.assertEquals(true, res[0].success, 'First should succeed');
        System.assertNotEquals(null, res[0].id);

        // 2 invalid - name
        System.assertEquals(false, res[1].success, 'Second should fail');
        System.assert(res[1].errorMessage != null && res[1].errorMessage.contains('Name is required'), 'Expect name error');

        // 3 invalid - close date
        System.assertEquals(false, res[2].success, 'Third should fail');
        System.assert(res[2].errorMessage != null && res[2].errorMessage.contains('CloseDate is required'), 'Expect close date error');

        // 4 valid
        System.assertEquals(true, res[3].success, 'Fourth should succeed');
        System.assertNotEquals(null, res[3].id);

        // Verify only 2 opportunities created
        Set<Id> createdIds = new Set<Id>();
        for (OpportunityCreator.Response r : res) {
            if (r.success && r.id != null) createdIds.add(r.id);
        }
        System.assertEquals(2, createdIds.size(), 'Expect two successful creates');
    }

    @IsTest
    static void test_EmptyInput_ReturnsEmptyList() {
        Test.startTest();
        List<OpportunityCreator.Response> res = OpportunityCreator.create(new List<OpportunityCreator.Request>());
        Test.stopTest();
        System.assertEquals(0, res.size(), 'Empty input should return empty result');
    }

    @IsTest
    static void test_NullInput_ReturnsEmptyList() {
        Test.startTest();
        List<OpportunityCreator.Response> res = OpportunityCreator.create(null);
        Test.stopTest();
        System.assertEquals(0, res.size(), 'Null input should return empty result');
    }
}
