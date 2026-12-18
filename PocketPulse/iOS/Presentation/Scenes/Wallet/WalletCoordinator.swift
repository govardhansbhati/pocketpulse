//
//  WalletNavigationStack.swift
//  PocketPulse
//
//  Created by govardhan singh bhati on 02/08/25.
//

import SwiftData
import SwiftUI

// MARK: - Wallet Navigation Stack
struct WalletNavigationStack: View {
    @Environment(\.modelContext) private var context
    @Environment(AppDI.self) private var appDI
    @State private var path = NavigationPath()
    @State private var presentingSheet: WalletRoute.Sheet?

    var body: some View {
        NavigationStack(path: $path) {
            appDI.walletFactory(context: context).makeWalletView()
                .navigationDestination(for: WalletRoute.self) { route in
                    route.destination
                }
                .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(item: $presentingSheet) { sheet in
            switch sheet {
            case .addCard(let card):
                appDI.walletFactory(context: context).makeAddCardSheet(cardToEdit: card, onSave: {})
            case .addAccount(let account):
                appDI.walletFactory(context: context).makeAddAccountSheet(accountToEdit: account, onSave: {})
            case .transfer:
                appDI.transactionFactory(context: context).makeAddTransferView()
            }
        }
        .environment(\.navigateWallet, NavigateAction { route in
            path.append(route)
        })
        .environment(\.presentWalletSheet, PresentSheetAction { sheet in
            presentingSheet = sheet
        })
    }
}

// MARK: - Wallet Navigation Routes
enum WalletRoute: Hashable {
    // Cases for pushing views onto the stack
    case accountDetail(AccountModel)
    case cardDetail(CardModel)

    @ViewBuilder
    var destination: some View {
        switch self {
        case .accountDetail(let account):
            AccountDetailView(account: account)
        case .cardDetail(let card):
            CardDetailView(card: card)
        }
    }

    // Defines sheets that can be presented from the Wallet screen
    // The associated value holds the item to be edited (or nil if adding a new one)
    enum Sheet: Identifiable {
        case addCard(CardModel?)
        case addAccount(AccountModel?)
        case transfer

        var id: String {
            switch self {
            case .addCard(let card):
                return "addCard_\(card?.id.uuidString ?? "new")"
            case .addAccount(let account):
                return "addAccount_\(account?.id.uuidString ?? "new")"
            case .transfer:
                return "transfer_new"
            }
        }
    }
}
