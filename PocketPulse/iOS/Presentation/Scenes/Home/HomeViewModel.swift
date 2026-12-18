//
//  HomeViewModel.swift
//  PocketPulse
//
//  Created by govardhan singh on 17/07/25.
//

import Foundation
import Observation

@Observable
@MainActor
final class HomeViewModel {
    var currentBalance: Double = 0
    var totalIncome: Double = 0
    var totalExpense: Double = 0
    var budgetLimit: Double = 50000 // Mock/Default
    var currentMonthlySpending: Double = 0
    var cards: [CardModel] = []
    var recentTransactions: [TransactionModel] = []
    var welcomeMessage: String = AppStrings.Home.welcomeMessage
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let useCase: HomeUseCaseProtocol
    private let transactionUseCase: TransactionUseCaseProtocol
    private let dataUpdateService: DataUpdateServiceProtocol
    @ObservationIgnored
    nonisolated(unsafe) private var observationTask: Task<Void, Never>?
    
    init(useCase: HomeUseCaseProtocol,
         transactionUseCase: TransactionUseCaseProtocol,
         dataUpdateService: DataUpdateServiceProtocol) {
        self.useCase = useCase
        self.transactionUseCase = transactionUseCase
        self.dataUpdateService = dataUpdateService
        setupSubscriptions()
    }
    
    deinit {
        observationTask?.cancel()
    }
    
    private func setupSubscriptions() {
        let transactionStream = dataUpdateService.transactionUpdates()
        let walletStream = dataUpdateService.walletUpdates()
        let billStream = dataUpdateService.billUpdates()
        
        observationTask = Task { [weak self] in
            await withTaskGroup(of: Void.self) { group in
                group.addTask { [weak self] in
                    for await _ in transactionStream {
                        guard let self, !Task.isCancelled else { return }
                        await self.load()
                    }
                }
                group.addTask { [weak self] in
                    for await _ in walletStream {
                        guard let self, !Task.isCancelled else { return }
                        await self.load()
                    }
                }
                group.addTask { [weak self] in
                    for await _ in billStream {
                        guard let self, !Task.isCancelled else { return }
                        await self.load()
                    }
                }
            }
        }
    }
    
    func deleteTransaction(_ transaction: TransactionModel) async {
        do {
            try await transactionUseCase.delete(transaction: transaction)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let summary = try await useCase.loadHome()
            currentBalance = summary.currentBalance
            totalIncome = summary.totalIncome
            totalExpense = summary.totalExpense
            currentMonthlySpending = summary.totalExpense // simplified for now
            // budgetLimit could be fetched from settings in future
            cards = summary.cards
            recentTransactions = summary.recentTransactions
            welcomeMessage = summary.welcomeMessage
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func budgetUsagePercentage() -> Double {
        guard budgetLimit > 0 else { return 0 }
        return (currentMonthlySpending / budgetLimit) * 100
    }
    
    func calculateProgressBarWidth(totalWidth: Double) -> Double {
        guard budgetLimit > 0 else { return 0 }
        return min(totalWidth * (currentMonthlySpending / budgetLimit), totalWidth)
    }
    
    var budgetRemainingDisplayString: String {
        return AppStrings.Home.budgetRemaining + ": " + (budgetLimit - currentMonthlySpending)
            .formatted(.currency(code: AppConstants.Currency.isoCode))
    }
}
