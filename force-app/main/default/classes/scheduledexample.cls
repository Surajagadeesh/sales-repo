public class scheduledexample  implements schedulable {
    public void execute(schedulablecontext sc){
        Database.executeBatch(new BatchExample(), 200);
    }

}