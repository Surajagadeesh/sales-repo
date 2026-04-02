trigger AcccountTrigger on Account(after insert){
    List<Contact> cons = new List<Contact>();
    
    for(Account acc : Trigger.new){
        Contact c = new Contact();
        c.LastName = acc.Name + 'Contact';
        c.AccountId = acc.id;
        cons.add(c);
    }
    insert cons;
}