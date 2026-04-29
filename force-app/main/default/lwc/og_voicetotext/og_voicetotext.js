/**
 * @description       : 
 * @author            : Sai Bharathwaj S
 * @group             : 
 * @last modified on  : 04-28-2026
 * @last modified by  : Sai Bharathwaj S
**/
import { LightningElement, track, api } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class Og_voicetotext extends LightningElement {
    @api recordId;
    @track transcript = '';
    @track isRecording = false;
    @track errorMessage ='';
    @track finalTranscript = '';

    recognition;

    connectedCallback(){
        const speechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;   
        if(speechRecognition){
            this.recognition = new speechRecognition();
            this.recognition.continuous = true;
            this.recognition.interimResults = true;
            this.recognition.lang = 'en-US';

            this.recognition.onresult = (event) => {
                let interimTranscript = '';
                for(let i = event.resultIndex; i < event.results.length; i++){
                    const transcriptChunk = event.results[i][0].transcript;
                    if(event.results[i].isFinal){
                        if(FORM_FACTOR === 'Small'){this.finalTranscript = transcriptChunk;}
                        if(FORM_FACTOR !== 'Small'){this.finalTranscript += transcriptChunk + ' ';}
                    } else {
                        interimTranscript += transcriptChunk;
                    }
                }
                this.transcript = this.finalTranscript + interimTranscript;
                //this.transcript = this.finalTranscript;
            };

            this.recognition.onerror = (event) => {
                this.errorMessage = 'Error occurred in recognition: ' + event.error;
                this.isRecording = false;
            };
        } else {
            this.errorMessage = 'Speech Recognition API not supported in this browser.';
        }   
    }

    startRecording(){
        if(this.recognition && !this.isRecording){
            this.transcript='';
            this.finalTranscript='';
            this.errorMessage='';
            this.recognition.start();
            this.isRecording = true;
        }
    }

    stopRecording(){
        if(this.recognition && this.isRecording){   
            this.recognition.stop();
            this.isRecording = false;
            
            // Save transcript to Notes__c field if recordId is available
            if(this.recordId && this.finalTranscript.trim()){
                this.saveTranscriptToField();
            }
            
            // Store the final transcript
            this.dispatchEvent(new CustomEvent('transcriptcomplete', {
                detail: {
                    transcript: this.finalTranscript.trim()
                },
                bubbles: true,
                composed: true
            }));
        }
    }

    saveTranscriptToField(){
        const fields = {
            Id: this.recordId,
            Notes__c: this.finalTranscript.trim()
        };
        
        const recordInput = { fields };
        updateRecord(recordInput)
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Transcript saved successfully',
                        variant: 'success'
                    })
                );
            })
            .catch(error => {
                this.errorMessage = 'Error saving transcript: ' + error.body.message;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: this.errorMessage,
                        variant: 'error'
                    })
                );
            });
    }

    get isStopDisabled(){
        return !this.isRecording;
    }

    get isStartEnabled(){
        return this.isRecording;
    }

    get hasErrorMessage(){
        return this.errorMessage.length != 0;
    }

    get shouldShowDefaultMessage(){
        return this.transcript.length == 0 && this.errorMessage.length == 0;
    }

    get shouldShowStoredTranscript(){
        return !this.isRecording && this.finalTranscript.length > 0;
    }
}