//
//  BillFactory.swift
//  PocketPulse
//
//  Created by Govardhan Singh Bhati on 31/12/25.
//

import SwiftData
import SwiftUI

@MainActor
struct BillFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> BillUseCaseProtocol {
        let billService = appDI.makeBillService(context: context)
        let cardsService = appDI.makeCardsService(context: context)
        return BillUseCase(billService: billService, cardsService: cardsService)
    }

    func makeBillViewModel() -> BillViewModel {
        BillViewModel(useCase: makeUseCase(), dataUpdateService: appDI.dataUpdateService)
    }

    func makeBillView() -> some View {
        BillView(viewModel: makeBillViewModel())
    }

    func makeAddBillSheet(billToEdit: BillModel?, onSave: @escaping () -> Void) -> some View {
        let viewModel = AddBillViewModel(useCase: makeUseCase(), dataUpdateService: appDI.dataUpdateService)
        return AddBillSheet(viewModel: viewModel, billToEdit: billToEdit, onSave: onSave)
    }

    func makeAddBorrowLendSheet(itemToEdit: BorrowLendModel?, onSave: @escaping () -> Void) -> some View {
        let viewModel = AddBorrowLendViewModel(useCase: makeUseCase(), dataUpdateService: appDI.dataUpdateService)
        return AddBorrowLendSheet(viewModel: viewModel, itemToEdit: itemToEdit, onSave: onSave)
    }
}
