//
//  StaticsViewModel.swift
//  PocketPulse
//
//  Created by govardhan singh bhati on 02/08/25.
//

import Observation
import SwiftData
import SwiftUI

@Observable
@MainActor
class StaticsViewModel {
    // Properties for the view
    var totalIncome: Double = 0
    var totalExpense: Double = 0
    var graphData: [DailyTotal] = []
    var filteredTransactions: [TransactionModel] = []
    var categoryStats: [ExpenseCategoryStat] = []
    
    var minTransactionDate: Date = .now
    var maxTransactionDate: Date = .now
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let useCase: StaticsUseCaseProtocol
    private let transactionUseCase: TransactionUseCaseProtocol
    private let dataUpdateService: DataUpdateServiceProtocol
    @ObservationIgnored
    nonisolated(unsafe) private var observationTask: Task<Void, Never>?
    
    init(useCase: StaticsUseCaseProtocol,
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
        observationTask = Task { [weak self] in
            for await _ in transactionStream {
                guard let self, !Task.isCancelled else { return }
                await self.load(
                    filter: self.currentFilter,
                    startDate: self.currentStartDate,
                    endDate: self.currentEndDate
                )
            }
        }
    }
    
    // State for filter
    private var currentFilter: TimeFilter = .thisWeek
    private var currentStartDate: Date?
    private var currentEndDate: Date?
    
    func validateDateRange(startDate: inout Date, endDate: inout Date) {
        if startDate > maxTransactionDate {
            startDate = maxTransactionDate
        }
        if endDate < startDate {
            endDate = startDate
        }
    }
    
    var savingsRate: Double {
        guard totalIncome > 0 else { return 0 }
        return max(0, (totalIncome - totalExpense) / totalIncome)
    }
    
    var savingsRateColor: Color {
        if savingsRate > 0.2 {
            return AppTheme.income
        } else if savingsRate > 0 {
            return .yellow
        } else {
            return AppTheme.expense
        }
    }
    
    var savingsRateMessage: String {
        return savingsRate > 0.2 ? AppStrings.Statics.savingsHealthy : AppStrings.Statics.savingsPush
    }
    
    var savingsRateStatusColor: Color {
        return AppTheme.adaptiveText.opacity(0.8)
    }

    func deleteTransaction(_ transaction: TransactionModel) async {
        do {
            try await transactionUseCase.delete(transaction: transaction)
            await load(filter: currentFilter, startDate: currentStartDate, endDate: currentEndDate)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func load(filter: TimeFilter, startDate: Date? = nil, endDate: Date? = nil) async {
        self.currentFilter = filter
        self.currentStartDate = startDate
        self.currentEndDate = endDate
        
        isLoading = true
        errorMessage = nil
        do {
            let summary = try await useCase.loadStats(filter: filter, startDate: startDate, endDate: endDate)
            self.totalIncome = summary.totalIncome
            self.totalExpense = summary.totalExpense
            self.graphData = summary.graphData
            self.filteredTransactions = summary.filteredTransactions
            self.categoryStats = summary.categoryStats
            self.minTransactionDate = summary.minTransactionDate
            self.maxTransactionDate = summary.maxTransactionDate
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
