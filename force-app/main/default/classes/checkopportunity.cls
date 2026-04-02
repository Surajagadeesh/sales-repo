public class checkopportunity {
    public void checkopportunitystage(opportunity opp){
    switch on opp.stageName{
        when 'prospecting'{
            system.debug('opportunity is in propecting site.');
        }
        when 'qualification'{
            system.debug('opportunity is being qualified.');
        }
        when 'closed won'{
            system.debug('congratulations! opportunity is won.');
        }
        when else{
            system.debug('other stage');
        }

}
}
}