trigger ContactTrigger on Contact (before insert) {
    ContactTriggerHandler.checkForDuplicates(Trigger.new);
}