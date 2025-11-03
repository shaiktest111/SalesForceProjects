public class ContactTriggerHandler {
    
    /**
     * Check for duplicate contacts before insert
     * Compares: FirstName, Phone, Email
     */
    public static void checkForDuplicates(List<Contact> newContacts) {
        
        // Step 1: Collect emails and phones from new contacts
        Set<String> emails = new Set<String>();
        Set<String> phones = new Set<String>();
        
        for (Contact con : newContacts) {
            if (String.isNotBlank(con.Email)) {
                emails.add(con.Email.toLowerCase());
            }
            if (String.isNotBlank(con.Phone)) {
                phones.add(con.Phone);
            }
        }
        
        // Step 2: Query existing contacts with matching email or phone
        List<Contact> existingContacts = [
            SELECT Id, FirstName, LastName, Email, Phone
            FROM Contact
            WHERE Email IN :emails OR Phone IN :phones
        ];
        
        // Step 3: Check each new contact against existing contacts
        for (Contact newCon : newContacts) {
            for (Contact existing : existingContacts) {
                
                // Check if all three match
                Boolean firstNameMatch = false;
                Boolean emailMatch = false;
                Boolean phoneMatch = false;
                
                // FirstName match check
                if (String.isNotBlank(newCon.FirstName) && 
                    String.isNotBlank(existing.FirstName)) {
                    firstNameMatch = newCon.FirstName.equalsIgnoreCase(existing.FirstName);
                }
                
                // Email match check
                if (String.isNotBlank(newCon.Email) && 
                    String.isNotBlank(existing.Email)) {
                    emailMatch = newCon.Email.equalsIgnoreCase(existing.Email);
                }
                
                // Phone match check
                if (String.isNotBlank(newCon.Phone) && 
                    String.isNotBlank(existing.Phone)) {
                    phoneMatch = newCon.Phone.equals(existing.Phone);
                }
                
                // If all three match, it's a duplicate!
                if (firstNameMatch && emailMatch && phoneMatch) {
                    String errorMsg = 'Duplicate Contact Found!\n\n' +
                                    'A contact with these details already exists:\n' +
                                    '• Name: ' + existing.FirstName + ' ' + existing.LastName + '\n' +
                                    '• Email: ' + existing.Email + '\n' +
                                    '• Phone: ' + existing.Phone + '\n\n' +
                                    'Contact ID: ' + existing.Id;
                    
                    newCon.addError(errorMsg);
                    break;  // Stop checking for this contact
                }
            }
        }}}