public class ListDemo {
    public void listMethod(){
        List<string> strList = new List<string>();
        List<string> strList2 = new List<string>();
        strList.add('usa');
        strList.add('uae');
        strList.add(1, 'uk'); 
        strList2.add('australia');
        strList2.addAll(strList);
        system.debug('strList =>'+strList);
        system.debug('strList2 =>'+strList2);
    }
    
}