//
//  NotificationViewModel.swift
//  PocketPulse
//
//  Created by govardhan singh on 02/01/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class NotificationViewModel {
    var notifications: [NotificationModel] = []
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let useCase: NotificationUseCaseProtocol
    
    init(useCase: NotificationUseCaseProtocol) {
        self.useCase = useCase
    }
    
    func loadNotifications() async {
        isLoading = true
        errorMessage = nil
        do {
            notifications = try await useCase.loadNotifications()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func markAllAsRead() {
        // Optimistic update
        notifications = notifications.map {
            let notification = $0
            notification.isRead = true
            return notification }
        Task {
            try? await useCase.markAllAsRead()
        }
    }
}
