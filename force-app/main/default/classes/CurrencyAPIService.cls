public with sharing class CurrencyAPIService {
    @AuraEnabled(cacheable=true)
    public static Decimal getExchangeRate(String baseCurrency, String targetCurrency){
        String endpoint = 'latest?base=' + baseCurrency + '&symbols=' + targetCurrency;
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:CurrencyAPI' + endpoint);
        req.setMethod('GET');
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if(res.getStatusCode() == 200){
            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> rates = (Map<String, Object>) result.get('rates');
            return (Decimal) rates.get(targetCurrency);
            
        }
        else{
            throw new CalloutException('API Call Failed: ' + res.getStatus());
        }
    }
    

}