@isTest
public class ContactTriggerHandlerTest {
    
    @isTest
    static void testNoDuplicate() {
        // Create first contact
        Contact con1 = new Contact();
        con1.FirstName = 'John';
        con1.LastName = 'Smith';
        con1.Email = 'john.smith@example.com';
        con1.Phone = '555-1234';
        
        insert con1;
        
        // Create different contact (not duplicate)
        Contact con2 = new Contact();
        con2.FirstName = 'Jane';  // Different first name
        con2.LastName = 'Doe';
        con2.Email = 'jane.doe@example.com';  // Different email
        con2.Phone = '555-5678';  // Different phone
        
        Test.startTest();
        
        // Should insert successfully (no duplicate)
        insert con2;
        
        Test.stopTest();
        
        // Verify both contacts exist
        List<Contact> contacts = [SELECT Id FROM Contact];
        System.assertEquals(2, contacts.size(), 'Both contacts should be created');
    }
    
    @isTest
    static void testDuplicateFound() {
        // Create first contact
        Contact con1 = new Contact();
        con1.FirstName = 'John';
        con1.LastName = 'Smith';
        con1.Email = 'john.smith@example.com';
        con1.Phone = '555-1234';
        
        insert con1;
        
        // Create duplicate contact (same FirstName, Email, Phone)
        Contact con2 = new Contact();
        con2.FirstName = 'John';  // Same
        con2.LastName = 'Johnson';  // Different last name is OK
        con2.Email = 'john.smith@example.com';  // Same
        con2.Phone = '555-1234';  // Same
        
        Test.startTest();
        
        Boolean exceptionThrown = false;
        try {
            insert con2;  // Should fail with duplicate error
        } catch (DmlException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Duplicate Contact Found'), 
                         'Error message should mention duplicate');
        }
        
        Test.stopTest();
        
        // Verify exception was thrown
        System.assert(exceptionThrown, 'Duplicate should be prevented');
        
        // Verify only one contact exists
        List<Contact> contacts = [SELECT Id FROM Contact];
        System.assertEquals(1, contacts.size(), 'Only first contact should exist');
    }
    
    @isTest
    static void testBulkInsertWithDuplicates() {
        // Create first contact
        Contact con1 = new Contact();
        con1.FirstName = 'John';
        con1.LastName = 'Smith';
        con1.Email = 'john.smith@example.com';
        con1.Phone = '555-1234';
        
        insert con1;
        
        // Create bulk list with some duplicates
        List<Contact> contactsToInsert = new List<Contact>();
        
        // Duplicate of con1
        Contact con2 = new Contact();
        con2.FirstName = 'John';
        con2.LastName = 'Doe';
        con2.Email = 'john.smith@example.com';
        con2.Phone = '555-1234';
        contactsToInsert.add(con2);
        
        // Unique contact
        Contact con3 = new Contact();
        con3.FirstName = 'Jane';
        con3.LastName = 'Williams';
        con3.Email = 'jane.williams@example.com';
        con3.Phone = '555-9999';
        contactsToInsert.add(con3);
        
        Test.startTest();
        
        // Use Database.insert with allOrNone = false
        Database.SaveResult[] results = Database.insert(contactsToInsert, false);
        
        Test.stopTest();
        
        // Verify results
        System.assertEquals(false, results[0].isSuccess(), 'Duplicate should fail');
        System.assertEquals(true, results[1].isSuccess(), 'Unique should succeed');
        
        // Verify only 2 contacts exist (original + unique)
        List<Contact> contacts = [SELECT Id FROM Contact];
        System.assertEquals(2, contacts.size());
    }
    
    @isTest
    static void testNullFields() {
        // Create contact with only LastName (no FirstName, Email, Phone)
        Contact con1 = new Contact();
        con1.LastName = 'Smith';
        
        Test.startTest();
        
        // Should insert successfully (no fields to compare)
        insert con1;
        
        Test.stopTest();
        
        // Verify contact exists
        List<Contact> contacts = [SELECT Id FROM Contact];
        System.assertEquals(1, contacts.size());
    }
}