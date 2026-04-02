trigger contacttrigger on Contact (before insert) {
    contactHandler.setphone(Trigger.new);

}