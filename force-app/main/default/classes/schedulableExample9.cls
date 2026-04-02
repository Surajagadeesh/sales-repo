public class schedulableExample9  implements schedulable{
    public void execute(schedulableContext sc){
        List<Task> tasks =[SELECT Id FROM Task WHERE CreatedDate < LAST_N_DAYS:30];
        delete tasks;
    }

}