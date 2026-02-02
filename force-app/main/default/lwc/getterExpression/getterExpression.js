import { LightningElement } from 'lwc';

export default class GetterExpression extends LightningElement {
    firstName='';
    lastName='';
    handleChange(event){
        const field= event.target.name;
        if(field==='First Name'){
            this.firstName=event.target.value;
        }
        else if(field==='Last Name'){
            this.lastName=event.target.value;
        }
    }
    get uppercaseName(){
        return `${this.firstName} ${this.lastName}`.toUpperCase();
    }
}