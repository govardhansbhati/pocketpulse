//
//  StaticsFactory.swift
//  PocketPulse
//
//  Created by Govardhan Singh Bhati on 31/12/25.
//

import SwiftData
import SwiftUI

@MainActor
struct StaticsFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> StaticsUseCaseProtocol {
        let transactions = appDI.makeTransactionsService(context: context)
        return StaticsUseCase(transactions: transactions)
    }

    func makeStaticsViewModel() -> StaticsViewModel {
        StaticsViewModel(
            useCase: makeUseCase(),
            transactionUseCase: appDI.makeTransactionUseCase(context: context),
            dataUpdateService: appDI.dataUpdateService
        )
    }

    func makeStaticsView() -> some View {
        StaticsView(viewModel: makeStaticsViewModel())
    }
}
