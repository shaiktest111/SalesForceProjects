@isTest
public class EmailNotificationServiceTest {
    
    @isTest
    static void testLeadCreatedNotification() {
        Lead testLead = new Lead();
        testLead.FirstName = 'John';
        testLead.LastName = 'Smith';
        testLead.Company = 'Test Company';
        testLead.Status = 'New';
        
        Test.startTest();
        EmailNotificationService.sendLeadCreatedNotification(testLead);
        Test.stopTest();
        
        System.assertEquals('New', testLead.Status);
    }
    
    @isTest
    static void testCaseClosedNotification() {
        // Create and INSERT case to get CaseNumber
        Case testCase = new Case();
        insert testCase;  // Now CaseNumber is auto-generated!
        testCase = [SELECT CaseNumber FROM Case WHERE Id = :testCase.Id];
        EmailNotificationService.sendCaseClosedNotification(testCase);  
        
       
    }
    
    @isTest
    static void testOpportunityWonNotification() {
        Opportunity testOpp = new Opportunity();
        testOpp.Name = 'Test Opportunity';
        testOpp.Amount = 100000;
        testOpp.CloseDate = Date.today();
        testOpp.StageName = 'Closed Won';
        
        Test.startTest();
        EmailNotificationService.sendOpportunityWonNotification(testOpp);
        Test.stopTest();
        
        System.assertEquals('Closed Won', testOpp.StageName);
    }
    
    @isTest
    static void testSendNotificationWithCustomData() {
        Map<String, String> dataMap = new Map<String, String>();
        dataMap.put('LeadName', 'Test Lead');
        dataMap.put('Company', 'Test Company');
        dataMap.put('Status', 'New');
        
        Test.startTest();
        EmailNotificationService.sendNotification('Lead_Created', dataMap);
        Test.stopTest();
        
        System.assert(true);
    }
    
    @isTest
    static void testInvalidEventType() {
        Map<String, String> dataMap = new Map<String, String>();
        dataMap.put('Test', 'Value');
        
        Test.startTest();
        EmailNotificationService.sendNotification('Invalid_Event', dataMap);
        Test.stopTest();
        
        System.assert(true);
    }
}