import { LightningElement } from 'lwc';

export default class DataBinding extends LightningElement {
    myvalue="sathveekaaa";
    handleChange(event){
        this.myvalue=event.target.value;
    }
}