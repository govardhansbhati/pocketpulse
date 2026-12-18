//
//  HomeNavigationStack.swift
//  PocketPulse
//
//  Created by govardhan singh on 04/01/25.
//

import SwiftData
import SwiftUI

// MARK: - Home Navigation Stack
struct HomeNavigationStack: View {
    @Environment(\.modelContext) private var context
    @Environment(AppDI.self) private var appDI
    @State private var path = NavigationPath()
    @State private var presentingSheet: HomeRoute.Sheet?

    var body: some View {
        NavigationStack(path: $path) {
            appDI.homeFactory(context: context).makeHomeView()
                .navigationDestination(for: HomeRoute.self) { route in
                    route.destination(context: context, appDI: appDI)
                }
        }
        .sheet(item: $presentingSheet) { sheet in
            switch sheet {
            case .addCard(let card):
                appDI.walletFactory(context: context).makeAddCardSheet(cardToEdit: card, onSave: {})
            case .balanceBreakdown:
                appDI.homeFactory(context: context).makeBreakdownView()
                    .presentationDetents([.medium, .large])
            case .addExpense:
                appDI.transactionFactory(context: context).makeAddExpenseView()
            case .addIncome:
                appDI.transactionFactory(context: context).makeAddIncomeView()
            }
        }
        .environment(\.navigateHome, NavigateAction { route in path.append(route) })
        .environment(\.presentSheet, PresentSheetAction { sheet in presentingSheet = sheet })
    }
}

// MARK: - Home Navigation Routes
enum HomeRoute: Hashable {
    // Cases for pushing views onto the stack
    case transactionList
    case allCards
    case notification

    // The destination builder for pushed views
    @MainActor @ViewBuilder
    func destination(context: ModelContext, appDI: AppDI) -> some View {
        switch self {
        case .transactionList:
            appDI.transactionFactory(context: context).makeTransactionListView()
        case .allCards:
            appDI.walletFactory(context: context).makeWalletView()
        case .notification:
            appDI.notificationFactory(context: context).makeNotificationView()
        }
    }

    // The Sheet enum now includes the balance breakdown case
    enum Sheet: Identifiable {
        case addCard(CardModel?)
        case balanceBreakdown
        case addExpense
        case addIncome

        var id: String {
            switch self {
            case .addCard: return "addOrEditCard"
            case .balanceBreakdown: return "balanceBreakdown"
            case .addExpense: return "addExpense"
            case .addIncome: return "addIncome"
            }
        }
    }
}
