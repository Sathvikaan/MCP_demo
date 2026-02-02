import { LightningElement } from 'lwc';
import opportunity_object from '@salesforce/schema/opportunity';
import name_field from '@salesforce/schema/opportunity.Name';
import close_date_field from '@salesforce/schema/opportunity.CloseDate';
import stage_field from '@salesforce/schema/opportunity.StageName';
import opportunity_Id from '@salesforce/schema/opportunity.Id';
export default class Lwc extends LightningElement {
    objectApiName = opportunity_object;
    recordId = opportunity_Id;
    Idfield= opportunity_Id;
    namefield= name_field;
    closeDatefield= close_date_field;
    stagefield= stage_field;
}