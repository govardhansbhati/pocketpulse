//
//  WalletFactory.swift
//  PocketPulse
//
//  Created by Govardhan Singh Bhati on 31/12/25.
//

import SwiftData
import SwiftUI

@MainActor
struct WalletFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> WalletUseCaseProtocol {
        let accountsService = appDI.makeAccountsService(context: context)
        let cardsService = appDI.makeCardsService(context: context)
        return WalletUseCase(accountsService: accountsService, cardsService: cardsService)
    }

    func makeWalletViewModel() -> WalletViewModel {
        WalletViewModel(useCase: makeUseCase(), dataUpdateService: appDI.dataUpdateService)
    }

    func makeWalletView() -> some View {
        WalletView(viewModel: makeWalletViewModel())
    }

    func makeAddCardSheet(cardToEdit: CardModel?, onSave: @escaping () -> Void) -> some View {
        let service = appDI.makeCardsService(context: context)
        let useCase = CardUseCase(service: service)
        let viewModel = AddCardViewModel(
            useCase: useCase,
            dataUpdateService: appDI.dataUpdateService,
            cardToEdit: cardToEdit
        )
        return AddCardSheet(viewModel: viewModel, cardToEdit: cardToEdit, onSave: onSave)
    }

    func makeAddAccountSheet(accountToEdit: AccountModel?, onSave: @escaping () -> Void) -> some View {
        let service = appDI.makeAccountsService(context: context)
        let useCase = AccountUseCase(service: service)
        let viewModel = AddAccountViewModel(
            useCase: useCase,
            dataUpdateService: appDI.dataUpdateService,
            accountToEdit: accountToEdit
        )
        return AddAccountSheet(viewModel: viewModel, accountToEdit: accountToEdit, onSave: onSave)
    }
}
