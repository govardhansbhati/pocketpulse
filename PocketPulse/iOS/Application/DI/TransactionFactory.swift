//
//  TransactionFactory.swift
//  PocketPulse
//
//  Created by govardhan singh bhati on 02/09/25.
//

import SwiftData
import SwiftUI

@MainActor
struct TransactionFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> TransactionUseCaseProtocol {
        appDI.makeTransactionUseCase(context: context)
    }

    func makeTransactionListViewModel() -> TransactionListViewModel {
        TransactionListViewModel(
            useCase: makeUseCase(),
            transactionsService: appDI.makeTransactionsService(context: context)
        )
    }

    func makeTransactionListView() -> some View {
        TransactionListView(viewModel: makeTransactionListViewModel())
    }

    func makeAddExpenseView(initialData: DetectedTransaction? = nil) -> some View {
        let transactionsService = appDI.makeTransactionsService(context: context)
        let accountsService = appDI.makeAccountsService(context: context)
        let cardsService = appDI.makeCardsService(context: context)

        let transactionUseCase = TransactionUseCase(
            service: transactionsService,
            accountService: accountsService,
            cardService: cardsService
        )
        let accountUseCase = AccountUseCase(service: accountsService)
        let cardUseCase = CardUseCase(service: cardsService)

        let initialAmount = initialData.map { String(format: "%.2f", $0.amount) } ?? ""
        let viewModel = AddExpenseViewModel(
            transactionUseCase: transactionUseCase,
            accountUseCase: accountUseCase,
            cardUseCase: cardUseCase,
            dataUpdateService: appDI.dataUpdateService,
            initialTitle: initialData?.title ?? "",
            initialAmount: initialAmount,
            initialCategory: initialData?.category ?? .food,
            initialDate: initialData?.date ?? .now,
            accountHint: initialData?.accountHint
        )
        return AddExpenseView(viewModel: viewModel)
    }

    func makeAddIncomeView(initialData: DetectedTransaction? = nil) -> some View {
        let transactionsService = appDI.makeTransactionsService(context: context)
        let accountsService = appDI.makeAccountsService(context: context)
        let cardsService = appDI.makeCardsService(context: context)

        let transactionUseCase = TransactionUseCase(
            service: transactionsService,
            accountService: accountsService,
            cardService: cardsService
        )
        let accountUseCase = AccountUseCase(service: accountsService)

        let initialAmount = initialData.map { String(format: "%.2f", $0.amount) } ?? ""
        let viewModel = AddIncomeViewModel(
            transactionUseCase: transactionUseCase,
            accountUseCase: accountUseCase,
            dataUpdateService: appDI.dataUpdateService,
            initialTitle: initialData?.title ?? "",
            initialAmount: initialAmount,
            initialCategory: initialData?.category ?? .salary,
            initialDate: initialData?.date ?? .now,
            accountHint: initialData?.accountHint
        )
        return AddIncomeView(viewModel: viewModel)
    }

    func makeAddTransferView() -> some View {
        let transactionsService = appDI.makeTransactionsService(context: context)
        let accountsService = appDI.makeAccountsService(context: context)
        let cardsService = appDI.makeCardsService(context: context)

        let transactionUseCase = TransactionUseCase(
            service: transactionsService,
            accountService: accountsService,
            cardService: cardsService
        )
        let accountUseCase = AccountUseCase(service: accountsService)

        let viewModel = AddTransferViewModel(
            transactionUseCase: transactionUseCase,
            accountUseCase: accountUseCase,
            dataUpdateService: appDI.dataUpdateService
        )
        return AddTransferView(viewModel: viewModel)
    }
}
