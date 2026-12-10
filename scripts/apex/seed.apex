// Run once in a clean demo org. Synthetic records only.
Account a = new Account(Name='Demo Consulting Client'); insert a;
Contact person = new Contact(LastName='Demo Contact',AccountId=a.Id); insert person;
String openStatus = [SELECT MasterLabel FROM CaseStatus WHERE IsClosed=false ORDER BY SortOrder LIMIT 1].MasterLabel;
List<Case> records = new List<Case>();
for (String priority : new List<String>{'High','Medium','Low'}) {
 records.add(new Case(AccountId=a.Id, ContactId=person.Id, Subject='Demo '+priority+' request', Status=openStatus, Origin='Phone', Priority=priority,Service_Category__c='Consulting'));
}
insert records;
System.debug('Created '+records.size()+' synthetic cases');