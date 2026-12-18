//
//  TransactionSMSParserTests.swift
//  PocketPulseTests
//
//  Created by govardhan singh on 08/09/26.
//

@testable import PocketPulse
import Testing

@Suite("Transaction SMS Parser Tests")
struct TransactionSMSParserTests {
    
    // MARK: - Debit / Expense Tests
    
    @Test("Parse HDFC Bank Debit SMS")
    func parseHDFCBankDebitSMS() throws {
        let text = "HDFC Bank Alert: A/c *1234 debited for Rs 450.00 on 08-Sep-26 at STARBUCKS. Avl Bal: INR 12,450.00"
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 450.00)
        #expect(result.type == .expense)
        #expect(result.category == .food)
        #expect(result.title.contains("Starbucks"))
        #expect(result.accountHint == "HDFC (••1234)")
    }
    
    @Test("Parse ICICI Credit Card SMS")
    func parseICICICreditCardSMS() throws {
        let text = "Dear Customer, INR 1,499.00 spent on your ICICI Card ending with 4321 at AMAZON on 08-Sep-26."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 1499.00)
        #expect(result.type == .expense)
        #expect(result.category == .shopping)
        #expect(result.title.contains("Amazon"))
        #expect(result.accountHint == "ICICI (••4321)")
    }
    
    @Test("Parse UPI Swiggy Payment")
    func parseUPISwiggyPayment() throws {
        let text = "Paid Rs.250.00 to SWIGGY via UPI ref 425612345678. Avl Bal Rs. 8420."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 250.00)
        #expect(result.type == .expense)
        #expect(result.category == .food)
        #expect(result.title.contains("Swiggy"))
    }
    
    @Test("Parse Uber Transport Payment")
    func parseUberTransportPayment() throws {
        let text = "Your SBI A/c ending 8765 is debited by Rs.1200.00 on 08-Sep-26 transfer to Uber."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 1200.00)
        #expect(result.type == .expense)
        #expect(result.category == .transport)
        #expect(result.title.contains("Uber"))
        #expect(result.accountHint == "SBI (••8765)")
    }
    
    @Test("Parse USD International Payment")
    func parseUSDInternationalPayment() throws {
        let text = "Charged $45.50 at Whole Foods on your Chase Visa card."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 45.50)
        #expect(result.type == .expense)
        #expect(result.category == .food)
    }
    
    // MARK: - Credit / Income Tests
    
    @Test("Parse Salary Credit")
    func parseSalaryCredit() throws {
        let text = "A/c *5678 credited with INR 75,000.00 on 01-Sep-26 by Salary. Avl Bal: INR 82,300.00"
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 75000.00)
        #expect(result.type == .income)
        #expect(result.category == .salary)
    }
    
    @Test("Parse Refund Credit")
    func parseRefundCredit() throws {
        let text = "Your account *9876 has been credited with Rs 499.00 refund from Flipkart."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 499.00)
        #expect(result.type == .income)
    }
    
    // MARK: - Family Transaction Tests
    
    @Test("Parse Sent Money To Family Expense")
    func parseSentMoneyToFamilyExpense() throws {
        let text = "Rs 2,500.00 debited from A/c *4321 on 01-Oct-26 transfer to Dad via UPI."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 2500.00)
        #expect(result.type == .expense)
        #expect(result.category == .family)
        #expect(result.title.contains("Dad"))
    }
    
    @Test("Parse Received Money From Family Income")
    func parseReceivedMoneyFromFamilyIncome() throws {
        let text = "A/c *1234 credited with Rs 5,000.00 on 01-Oct-26 received from Mom via UPI."
        let result = try #require(TransactionSMSParser.parse(text: text))
        
        #expect(result.amount == 5000.00)
        #expect(result.type == .income)
        #expect(result.category == .family)
        #expect(result.title.contains("Mom"))
    }
    
    // MARK: - Safety & Filter Tests
    
    @Test("Ignore Pure OTP Message")
    func ignorePureOTPMessage() {
        let otpText = "Your OTP for login to your HDFC Bank NetBanking is 492018. Do not share with anyone."
        let result = TransactionSMSParser.parse(text: otpText)
        
        #expect(result == nil, "Parser should ignore pure OTP security messages")
    }
    
    @Test("Ignore Non-Financial Message")
    func ignoreNonFinancialMessage() {
        let randomText = "Hey, are we still meeting today at Starbucks?"
        let result = TransactionSMSParser.parse(text: randomText)
        
        #expect(result == nil, "Parser should ignore random text without financial triggers and amounts")
    }
}
