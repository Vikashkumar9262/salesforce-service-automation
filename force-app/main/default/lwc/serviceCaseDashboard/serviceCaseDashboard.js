import { LightningElement, wire } from 'lwc';
import recentCases from '@salesforce/apex/ServiceCaseController.recentCases';
import searchCases from '@salesforce/apex/ServiceCaseController.searchCases';
import { refreshApex } from '@salesforce/apex';
const columns = [
 { label: 'Case', fieldName: 'CaseNumber' }, { label: 'Subject', fieldName: 'Subject' },
 { label: 'Status', fieldName: 'Status' }, { label: 'Priority', fieldName: 'Priority' },
 { label: 'SLA due', fieldName: 'SLA_Due__c', type: 'date', typeAttributes: {year:'numeric',month:'short',day:'2-digit',hour:'2-digit',minute:'2-digit'} },
 { label: 'Escalated', fieldName: 'Escalated__c', type: 'boolean' }
];
export default class ServiceCaseDashboard extends LightningElement {
 columns = columns; rows = []; keyword = ''; error = ''; busy = false; searching = false; wiredResult;
 @wire(recentCases) wiredCases(result) {
   this.wiredResult = result;
   if (!this.searching) {
     if (result.data) { this.rows = result.data; this.error = ''; }
     else if (result.error) { this.rows = []; this.error = result.error.body?.message || 'Unable to load cases'; }
   }
 }
 handleChange(event) { this.keyword = event.target.value; }
 async handleSearch() {
   this.busy = true; this.error = '';
   try {
     if (!this.keyword.trim()) { this.searching = false; await refreshApex(this.wiredResult); this.rows = this.wiredResult.data || []; }
     else { this.searching = true; this.rows = await searchCases({ keyword: this.keyword }); }
   } catch (e) { this.rows = []; this.error = e.body?.message || 'Search failed'; }
   finally { this.busy = false; }
 }
 get count() { return this.rows.length; }
}