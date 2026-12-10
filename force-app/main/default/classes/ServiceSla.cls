public class ServiceSla {
    public static void apply(List<Case> records, Map<Id, Case> previous) {
        for (Case c : records) {
            Case old = previous == null ? null : previous.get(c.Id);
            if (old == null || c.Priority != old.Priority || c.SLA_Due__c == null) {
                Integer hours = c.Priority == 'High' ? 4 : (c.Priority == 'Low' ? 48 : 24);
                c.SLA_Due__c = System.now().addHours(hours);
            }
        }
    }
}
