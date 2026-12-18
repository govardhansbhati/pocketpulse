//
//  ProfileFactory.swift
//  PocketPulse
//
//  Created by govardhan singh bhati on 02/09/25.
//

import SwiftData
import SwiftUI

@MainActor
struct ProfileFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeDataManagementUseCase() -> DataManagementUseCaseProtocol {
        appDI.makeDataManagementUseCase(context: context)
    }

    func makeDataManagementViewModel() -> DataManagementViewModel {
        DataManagementViewModel(useCase: makeDataManagementUseCase())
    }

    func makeDataManagementView() -> some View {
        DataManagementView(viewModel: makeDataManagementViewModel())
    }
}
