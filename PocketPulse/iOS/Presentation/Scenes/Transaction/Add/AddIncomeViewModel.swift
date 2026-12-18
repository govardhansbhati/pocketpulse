//
//  AddIncomeViewModel.swift
//  PocketPulse
//
//  Created by govardhan singh on 13/07/25.
//

import Foundation
import Observation
import SwiftData
import SwiftUI

@Observable
@MainActor
class AddIncomeViewModel {
    var title: String = ""
    var amount: String = ""
    var category: TransactionCategory = .salary // Default income category
    var date: Date = .now
    var selectedAccount: AccountModel?
    
    var accounts: [AccountModel] = []
    
    private let transactionUseCase: TransactionUseCaseProtocol
    private let accountUseCase: AccountUseCaseProtocol
    private let dataUpdateService: DataUpdateServiceProtocol
    private let accountHint: String?
    
    init(transactionUseCase: TransactionUseCaseProtocol,
         accountUseCase: AccountUseCaseProtocol,
         dataUpdateService: DataUpdateServiceProtocol,
         initialTitle: String = "",
         initialAmount: String = "",
         initialCategory: TransactionCategory = .salary,
         initialDate: Date = .now,
         accountHint: String? = nil) {
        self.transactionUseCase = transactionUseCase
        self.accountUseCase = accountUseCase
        self.dataUpdateService = dataUpdateService
        self.title = initialTitle
        self.amount = initialAmount
        self.category = initialCategory
        self.date = initialDate
        self.accountHint = accountHint
    }
    
    func fetchData() async {
        do {
            self.accounts = try await accountUseCase.fetchAccounts()
            if selectedAccount == nil {
                if let hint = accountHint?.lowercased(),
                   let matched = accounts.first(where: {
                       let nameMatch = hint.contains($0.name.lowercased())
                       let instMatch = hint.contains($0.institution.lowercased())
                       let numMatch = ($0.accountNumber?.count ?? 0 >= 4) && hint.contains($0.accountNumber?.suffix(4) ?? "")
                       return nameMatch || instMatch || numMatch
                   }) {
                    selectedAccount = matched
                } else {
                    selectedAccount = accounts.first
                }
            }
        } catch {
            print("Error fetching accounts: \(error)")
        }
    }

    func saveTransaction() async -> Result<Void, ValidationError> {
        guard !title.isEmpty else { return .failure(.missingTitle(field: "title")) }
        guard let amountValue = Double(amount), amountValue > 0 else { return .failure(.invalidAmount) }
        guard let account = selectedAccount else { return .failure(.missingAccount) }

        let newTransaction = TransactionModel(
            title: title,
            amount: amountValue,
            type: .income,
            category: category,
            date: date,
            linkedAccountID: account.id
        )
        
        do {
            try await transactionUseCase.add(transaction: newTransaction)
            
            // Notify via service
            dataUpdateService.notifyTransactionUpdated()
            
            return .success(())
        } catch {
             print("Error saving income: \(error)")
             return .failure(.custom(message: "Failed to save income"))
        }
    }
}
