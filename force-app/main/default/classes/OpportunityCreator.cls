/**
 * @description Invocable Apex to create Opportunity records in bulk with user-mode DML.
 * Respects sharing, bulkified, and returns per-request results.
 * @author Agentforce
 * @group Opportunities
 * @since 1.0
 */
public with sharing class OpportunityCreator {
    /**
     * @description Request DTO for creating an Opportunity.
     */
    public class Request {
        @InvocableVariable(required=true description='Opportunity Name')
        public String name;

        @InvocableVariable(required=true description='Stage Name')
        public String stageName;

        @InvocableVariable(required=true description='Close Date (YYYY-MM-DD)')
        public Date closeDate;

        @InvocableVariable(description='Related Account Id')
        public Id accountId;

        @InvocableVariable(description='Amount')
        public Decimal amount;

        @InvocableVariable(description='Owner Id to assign the Opportunity to')
        public Id ownerId;

        @InvocableVariable(description='Record Type Id for the Opportunity')
        public Id recordTypeId;

        @InvocableVariable(description='Opportunity Type')
        public String type;

        @InvocableVariable(description='Lead Source')
        public String leadSource;
    }

    /**
     * @description Response DTO representing operation outcome per input.
     */
    public class Response {
        @InvocableVariable(description='Id of the created Opportunity (when success=true)')
        public Id id;

        @InvocableVariable(description='Whether the record was created successfully')
        public Boolean success;

        @InvocableVariable(description='Error message if creation failed')
        public String errorMessage;
    }

    /**
     * @description Creates Opportunity records for each provided request.
     * Bulkified and executed in USER_MODE to respect field-level security and CRUD.
     * Returns a 1:1 list of Response entries aligned with input order.
     */
    @InvocableMethod(label='Create Opportunities' description='Creates Opportunity records from provided inputs')
    public static List<Response> create(List<Request> requests) {
        // Return early on null/empty input
        if (requests == null || requests.isEmpty()) {
            return new List<Response>();
        }

        // Build Opportunities while validating minimal required fields
        List<Opportunity> toInsert = new List<Opportunity>();
        // Track indexes of valid rows so we can map SaveResults back
        List<Integer> validIndexes = new List<Integer>();
        // Pre-fill responses for invalid inputs to keep alignment with requests
        List<Response> responses = new List<Response>();
        responses.resize(requests.size());

        for (Integer i = 0; i < requests.size(); i++) {
            Request req = requests[i];
            Response res = new Response();
            // Basic validation
            if (req == null) {
                res.success = false;
                res.errorMessage = 'Null request payload at index ' + i;
                responses[i] = res;
                continue;
            }
            if (String.isBlank(req.name)) {
                res.success = false;
                res.errorMessage = 'Name is required';
                responses[i] = res;
                continue;
            }
            if (String.isBlank(req.stageName)) {
                res.success = false;
                res.errorMessage = 'StageName is required';
                responses[i] = res;
                continue;
            }
            if (req.closeDate == null) {
                res.success = false;
                res.errorMessage = 'CloseDate is required';
                responses[i] = res;
                continue;
            }

            Opportunity opp = new Opportunity();
            opp.Name = req.name;
            opp.StageName = req.stageName;
            opp.CloseDate = req.closeDate;

            if (req.accountId != null) opp.AccountId = req.accountId;
            if (req.amount != null) opp.Amount = req.amount;
            if (req.ownerId != null) opp.OwnerId = req.ownerId;
            if (req.recordTypeId != null) opp.RecordTypeId = req.recordTypeId;
            if (!String.isBlank(req.type)) opp.Type = req.type;
            if (!String.isBlank(req.leadSource)) opp.LeadSource = req.leadSource;

            toInsert.add(opp);
            validIndexes.add(i);
            // placeholder; will fill after DML
            responses[i] = res;
        }

        if (!toInsert.isEmpty()) {
            // Perform DML in USER_MODE so CRUD/FLS are enforced
            Database.SaveResult[] results = Database.insert(toInsert, false, AccessLevel.USER_MODE);
            for (Integer j = 0; j < results.size(); j++) {
                Integer originalIndex = validIndexes[j];
                Response res = responses[originalIndex];
                Database.SaveResult sr = results[j];
                if (sr.isSuccess()) {
                    res.id = sr.getId();
                    res.success = true;
                    res.errorMessage = null;
                } else {
                    res.success = false;
                    // Aggregate error messages
                    String msg = '';
                    for (Database.Error e : sr.getErrors()) {
                        msg += (msg == null || msg == '' ? '' : ' | ') + e.getMessage();
                    }
                    res.errorMessage = msg;
                }
                responses[originalIndex] = res;
            }
        }

        // Ensure all null entries (should be none) are populated
        for (Integer k = 0; k < responses.size(); k++) {
            if (responses[k] == null) {
                Response r = new Response();
                r.success = false;
                r.errorMessage = 'Unknown error while preparing response';
                responses[k] = r;
            }
        }

        return responses;
    }
}
