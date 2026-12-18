//
//  HomeFactory.swift
//  PocketPulse
//
//  Created by Govardhan Singh Bhati on 28/12/25.
//

import SwiftData
import SwiftUI

@MainActor
struct HomeFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> HomeUseCaseProtocol {
        let accounts = appDI.makeAccountsService(context: context)
        let cards = appDI.makeCardsService(context: context)
        let transactions = appDI.makeTransactionsService(context: context)
        return HomeUseCase(accounts: accounts, cards: cards, transactions: transactions)
    }

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            useCase: makeUseCase(),
            transactionUseCase: appDI.makeTransactionUseCase(context: context),
            dataUpdateService: appDI.dataUpdateService
        )
    }

    func makeHomeView() -> some View {
        HomeView(viewModel: makeHomeViewModel())
    }

    func makeBreakdownView() -> some View {
        let accounts = appDI.makeAccountsService(context: context)
        let cards = appDI.makeCardsService(context: context)
        let walletUseCase = WalletUseCase(accountsService: accounts, cardsService: cards)
        let viewModel = BreakdownViewModel(walletUseCase: walletUseCase)
        return BreakdownView(viewModel: viewModel)
    }
}
