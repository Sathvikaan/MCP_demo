/**
 * @description Creates a new Account record with the Name "AgentforceVibe".
 * Follows org standards: with sharing, Database methods, return-early, and basic error handling.
 * No hardcoded Ids or URLs. No System.debug in production code.
 */
public with sharing class AgentforceVibeAccountCreator {

    /**
     * Creates an Account named "AgentforceVibe".
     * Returns the Id of the created Account, or null if the insert failed.
     * Uses USER_MODE to respect field-level security and sharing.
     */
    public static Id createAgentforceVibeAccount() {
        // Return early if a conflicting context is detected (none for this simple method)
        Account acc = new Account(Name = 'AgentforceVibe');

        // Use Database.insert with USER_MODE and capture the SaveResult for error handling
        Database.SaveResult sr = Database.insert(acc, false, AccessLevel.USER_MODE);

        if (sr != null && sr.isSuccess()) {
            return sr.getId();
        }

        // Optionally, surface the first error message via exception to caller
        if (sr != null && sr.getErrors() != null && sr.getErrors().size() > 0) {
            // Throw a meaningful exception while avoiding leaking sensitive details
            Database.Error e = sr.getErrors()[0];
            // You could also choose to return null; throwing makes failures explicit
            throw new AuraHandledException('Failed to create Account: ' + e.getMessage());
        }

        return null;
    }
}
