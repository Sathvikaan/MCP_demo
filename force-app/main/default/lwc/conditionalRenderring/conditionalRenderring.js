import { LightningElement } from 'lwc';

export default class ConditionalRenderring extends LightningElement {
    isVisible = true;
    handleCheckboxChange(event){
        this.isVisible = event.target.checked;
    }
}