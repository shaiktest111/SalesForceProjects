public class EmailNotificationService {
    
    public static void sendNotification(String eventType, Map<String, String> dataMap) {
        
        List<Email_Notification_Config__mdt> configs = [
            SELECT Event_Type__c, Recipient_Email__c, Email_Subject__c,
                   Email_Body__c, Is_Active__c, Send_Immediately__c, Priority__c
            FROM Email_Notification_Config__mdt
            WHERE Event_Type__c = :eventType
            AND Is_Active__c = true
            ORDER BY Priority__c ASC
            LIMIT 1
        ];
        
        if (configs.isEmpty()) {
            System.debug('No email configuration found for event: ' + eventType);
            return;
        }
        
        Email_Notification_Config__mdt config = configs[0];
        
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new String[] { config.Recipient_Email__c });
        
        // Replace placeholders in subject - with null check
        String subject = config.Email_Subject__c;
        if (subject != null && dataMap != null) {
            for (String key : dataMap.keySet()) {
                String value = dataMap.get(key);
                if (value != null) {
                    subject = subject.replace('{' + key + '}', value);
                }
            }
        }
        email.setSubject(subject);
        
        // Replace placeholders in body - with null check
        String body = config.Email_Body__c;
        if (body != null && dataMap != null) {
            for (String key : dataMap.keySet()) {
                String value = dataMap.get(key);
                if (value != null) {
                    body = body.replace('{' + key + '}', value);
                }
            }
        }
        email.setPlainTextBody(body);
        
        if (config.Send_Immediately__c) {
            try {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
                System.debug('Email sent successfully for event: ' + eventType);
            } catch (Exception e) {
                System.debug('Error sending email: ' + e.getMessage());
            }
        }
    }
    
    public static void sendLeadCreatedNotification(Lead newLead) {
        Map<String, String> dataMap = new Map<String, String>();
        
        String firstName = newLead.FirstName != null ? newLead.FirstName : '';
        String lastName = newLead.LastName != null ? newLead.LastName : '';
        dataMap.put('LeadName', firstName + ' ' + lastName);
        dataMap.put('Company', newLead.Company != null ? newLead.Company : 'N/A');
        dataMap.put('Status', newLead.Status != null ? newLead.Status : 'N/A');
        
        sendNotification('Lead_Created', dataMap);
    }
    
    public static void sendCaseClosedNotification(Case closedCase) {
        Map<String, String> dataMap = new Map<String, String>();
        
        dataMap.put('CaseNumber', closedCase.CaseNumber != null ? closedCase.CaseNumber : 'N/A');
        dataMap.put('Subject', closedCase.Subject != null ? closedCase.Subject : 'No Subject');
        dataMap.put('Resolution', closedCase.Description != null ? closedCase.Description : 'N/A');
        
        sendNotification('Case_Closed', dataMap);
    }
    
    public static void sendOpportunityWonNotification(Opportunity wonOpp) {
        Map<String, String> dataMap = new Map<String, String>();
        
        dataMap.put('OpportunityName', wonOpp.Name != null ? wonOpp.Name : 'N/A');
        dataMap.put('Amount', wonOpp.Amount != null ? String.valueOf(wonOpp.Amount) : '0');
        dataMap.put('CloseDate', wonOpp.CloseDate != null ? String.valueOf(wonOpp.CloseDate) : 'N/A');
        
        sendNotification('Opportunity_Won', dataMap);
    }
}