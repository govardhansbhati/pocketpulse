//
//  TransactionDetectionManagerTests.swift
//  PocketPulseTests
//
//  Created by govardhan singh on 08/09/26.
//

import Foundation
@testable import PocketPulse
import Testing

@Suite("Transaction Detection Manager Tests", .serialized)
@MainActor
struct TransactionDetectionManagerTests {
    
    init() {
        // Clean up test keys
        UserDefaults.standard.removeObject(forKey: "pocketpulse.pendingTransactions.queue")
        UserDefaults.standard.removeObject(forKey: "pocketpulse.pendingTransactions.dismissed")
        TransactionDetectionManager.shared.pendingTransactions = []
        TransactionDetectionManager.shared.activePromptTransaction = nil
    }
    
    @Test("Add Detected Transaction")
    func addDetectedTransaction() {
        let manager = TransactionDetectionManager.shared
        let item = DetectedTransaction(
            rawText: "HDFC debited 450",
            amount: 450.0,
            title: "Starbucks",
            type: .expense,
            category: .food,
            source: .clipboard
        )
        
        manager.addDetectedTransaction(item)
        
        #expect(manager.pendingTransactions.count == 1)
        #expect(manager.activePromptTransaction?.title == "Starbucks")
    }
    
    @Test("Deduplication Prevents Duplicates")
    func deduplicationPreventsDuplicates() {
        let manager = TransactionDetectionManager.shared
        let item1 = DetectedTransaction(
            rawText: "HDFC debited 450",
            amount: 450.0,
            title: "Starbucks",
            type: .expense,
            category: .food,
            source: .clipboard
        )
        let item2 = DetectedTransaction(
            rawText: "HDFC debited 450 duplicate",
            amount: 450.0,
            title: "Starbucks",
            type: .expense,
            category: .food,
            source: .shortcut
        )
        
        manager.addDetectedTransaction(item1)
        manager.addDetectedTransaction(item2)
        
        #expect(manager.pendingTransactions.count == 1, "Duplicate content hash should not be added again")
    }
    
    @Test("Dismiss Transaction Promotes Next")
    func dismissTransactionPromotesNext() {
        let manager = TransactionDetectionManager.shared
        let item1 = DetectedTransaction(
            rawText: "SMS 1",
            amount: 100.0,
            title: "Merchant 1",
            type: .expense,
            source: .clipboard
        )
        let item2 = DetectedTransaction(
            rawText: "SMS 2",
            amount: 200.0,
            title: "Merchant 2",
            type: .expense,
            source: .shortcut
        )
        
        manager.addDetectedTransaction(item1)
        manager.addDetectedTransaction(item2)
        
        #expect(manager.activePromptTransaction?.id == item1.id)
        
        manager.dismissTransaction(item1)
        
        #expect(manager.pendingTransactions.count == 1)
        #expect(manager.activePromptTransaction?.id == item2.id)
    }
}
