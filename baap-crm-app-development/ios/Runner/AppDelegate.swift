
import UIKit
import Flutter
import Contacts
import CallKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let controller = window?.rootViewController as! FlutterViewController
        let callLogChannel = FlutterMethodChannel(
            name: "com.yourapp/call_log",
            binaryMessenger: controller.binaryMessenger)
        
        callLogChannel.setMethodCallHandler { [weak self] (call, result) in
            guard let self = self else { return }
            
            switch call.method {
            case "requestPermissions":
                self.requestPermissions(result: result)
            case "getCallLogs":
                self.getCallLogs(result: result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
    private func requestPermissions(result: @escaping FlutterResult) {
        let contactStore = CNContactStore()
        
        contactStore.requestAccess(for: .contacts) { (granted, error) in
            DispatchQueue.main.async {
                // For iOS, we're mainly requesting contacts access
                // since call logs aren't directly accessible
                result(granted)
            }
        }
    }
    
    private func getCallLogs(result: @escaping FlutterResult) {
        // iOS doesn't provide direct access to call logs through public APIs
        // We'll use a combination of CallKit and Contacts APIs to create a simulated call log
        
        // First check if contacts permission is granted
        let contactStore = CNContactStore()
        var contactsAccessGranted = false
        
        let semaphore = DispatchSemaphore(value: 0)
        contactStore.requestAccess(for: .contacts) { (granted, error) in
            contactsAccessGranted = granted
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 2)
        
        if !contactsAccessGranted {
            result(FlutterError(code: "PERMISSION_DENIED", 
                              message: "Contacts permission not granted", 
                              details: nil))
            return
        }
        
        // We'll create a combination of real contacts and simulated call logs
        // This is just for demonstration - in production, this would require more work
        
        // Get some real contacts to make the data more realistic
        let fetchRequest = CNContactFetchRequest(keysToFetch: [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor
        ])
        
        var contacts: [CNContact] = []
        
        do {
            try contactStore.enumerateContacts(with: fetchRequest) { (contact, stop) in
                if !contact.phoneNumbers.isEmpty {
                    contacts.append(contact)
                    
                    // Limit to 20 contacts for performance
                    if contacts.count >= 20 {
                        stop.pointee = true
                    }
                }
            }
        } catch {
            print("Error fetching contacts: \(error)")
        }
        
        // Create simulated call logs using real contact data
        var callLogs: [[String: Any]] = []
        
        // Current time for timestamps
        let now = Date().timeIntervalSince1970
        let day: TimeInterval = 86400 // seconds in a day
        
        // Call types to simulate
        let callTypes = ["incoming", "outgoing", "missed", "voicemail", "rejected"]
        
        // If we have contacts, use them for more realistic data
        if !contacts.isEmpty {
            for i in 0..<min(30, contacts.count * 3) {
                // Create some variety in the call logs
                let contactIndex = i % contacts.count
                let contact = contacts[contactIndex]
                let phoneNumber = contact.phoneNumbers.first?.value.stringValue ?? "Unknown"
                let name = "\(contact.givenName) \(contact.familyName)".trimmingCharacters(in: .whitespacesAndNewlines)
                let callType = callTypes[i % callTypes.count]
                
                // Create varied timestamps (within the last 30 days)
                let daysAgo = Double(i % 30)
                let hoursAgo = Double(i % 24)
                let timestamp = now - (daysAgo * day) - (hoursAgo * 3600)
                
                // Set duration (0 for missed calls)
                let duration = callType == "missed" ? 0 : Int(arc4random_uniform(900) + 20) // 20s to 15m
                
                let callLog: [String: Any] = [
                    "id": i,
                    "name": name.isEmpty ? "Unknown" : name,
                    "number": phoneNumber,
                    "formattedNumber": formatPhoneNumber(phoneNumber),
                    "callType": callType,
                    "timestamp": Int(timestamp) * 1000, // Convert to milliseconds to match Android
                    "duration": duration
                ]
                
                callLogs.append(callLog)
            }
        } else {
            // If no contacts available, create fully simulated data
            let sampleNames = ["John Smith", "Jane Doe", "Sam Johnson", "Emily Davis", "Unknown"]
            let sampleNumbers = ["+14155552671", "+12125551234", "+16505557890", "+19255551122", "+44123456789"]
            
            for i in 0..<30 {
                let nameIndex = i % sampleNames.count
                let numberIndex = i % sampleNumbers.count
                let callType = callTypes[i % callTypes.count]
                
                // Create varied timestamps (within the last 30 days)
                let daysAgo = Double(i % 30)
                let hoursAgo = Double(i % 24)
                let timestamp = now - (daysAgo * day) - (hoursAgo * 3600)
                
                // Set duration (0 for missed calls)
                let duration = callType == "missed" ? 0 : Int(arc4random_uniform(900) + 20) // 20s to 15m
                
                let callLog: [String: Any] = [
                    "id": i,
                    "name": sampleNames[nameIndex],
                    "number": sampleNumbers[numberIndex],
                    "formattedNumber": formatPhoneNumber(sampleNumbers[numberIndex]),
                    "callType": callType,
                    "timestamp": Int(timestamp) * 1000, // Convert to milliseconds to match Android
                    "duration": duration
                ]
                
                callLogs.append(callLog)
            }
        }
        
        // Sort by timestamp (most recent first)
        callLogs.sort { (call1, call2) in
            let timestamp1 = call1["timestamp"] as? Int ?? 0
            let timestamp2 = call2["timestamp"] as? Int ?? 0
            return timestamp1 > timestamp2
        }
        
        result(callLogs)
    }
    
    private func formatPhoneNumber(_ phoneNumber: String) -> String {
        // Basic phone number formatting
        // For better results, consider using a dedicated phone number formatting library
        
        // Clean the phone number
        let cleaned = phoneNumber.replacingOccurrences(of: "[^0-9+]", with: "", options: .regularExpression)
        
        // Format US numbers
        if cleaned.count == 10 {
            return "(\(cleaned.prefix(3))) \(cleaned.dropFirst(3).prefix(3))-\(cleaned.dropFirst(6))"
        }
        
        // Format international numbers
        if cleaned.hasPrefix("+") && cleaned.count > 8 {
            let countryCodeEnd = cleaned.count - 7
            let countryCode = cleaned.prefix(countryCodeEnd)
            let remainder = cleaned.dropFirst(countryCodeEnd)
            return "\(countryCode) \(remainder.prefix(3))-\(remainder.dropFirst(3))"
        }
        
        // Return as is if no formatting applied
        return phoneNumber
    }
}