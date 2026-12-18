//
//  NotificationFactory.swift
//  PocketPulse
//
//  Created by govardhan singh on 02/01/26.
//

import SwiftData
import SwiftUI

@MainActor
struct NotificationFactory {
    let appDI: AppDI
    let context: ModelContext

    func makeUseCase() -> NotificationUseCaseProtocol {
        let service = appDI.makeNotificationService(context: context)
        return NotificationUseCase(service: service)
    }

    func makeNotificationViewModel() -> NotificationViewModel {
        NotificationViewModel(useCase: makeUseCase())
    }

    func makeNotificationView() -> some View {
        NotificationView(viewModel: makeNotificationViewModel())
    }
}
