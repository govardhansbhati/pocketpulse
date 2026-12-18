//
//  NavigationManager.swift
//  PocketPulse
//
//  Created by govardhan singh on 26/03/25.
//

import SwiftUI

// MARK: - Reusable Navigation Actions

/// A generic struct that encapsulates a navigation action.
/// This allows views to trigger navigation without needing a direct reference
/// to a `NavigationPath` or `NavigationStack`.
struct NavigateAction<RouteType> {
    typealias Action = (RouteType) -> Void
    let action: Action

    func callAsFunction(_ route: RouteType) {
        action(route)
    }
}

/// A generic struct similar to `NavigateAction`, but specifically for presenting sheets.
/// It requires the `SheetType` to be `Identifiable` to work with the `.sheet(item:)` modifier.
struct PresentSheetAction<SheetType: Identifiable> {
    let action: (SheetType) -> Void
    func callAsFunction(_ sheet: SheetType) { action(sheet) }
}

struct PresentSideMenuAction {
    let action: () -> Void
    func callAsFunction() { action() }
}

// MARK: - Environment Values

extension EnvironmentValues {
    @Entry var navigateHome: NavigateAction<HomeRoute>?
    @Entry var presentSheet: PresentSheetAction<HomeRoute.Sheet>?
    @Entry var presentSideMenu: PresentSideMenuAction?
    @Entry var navigateStatics: NavigateAction<StaticsRoute>?
    @Entry var navigateBill: NavigateAction<BillRoute>?
    @Entry var presentBillSheet: PresentSheetAction<BillRoute.Sheet>?
    @Entry var navigateWallet: NavigateAction<WalletRoute>?
    @Entry var presentWalletSheet: PresentSheetAction<WalletRoute.Sheet>?
}
