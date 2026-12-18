//
//  DataManagementViewModel.swift
//  PocketPulse
//
//  Created by govardhan singh bhati on 02/09/25.
//

import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class DataManagementViewModel {
    var csvData: Data?
    var isShowingShareSheet = false
    var isShowingResetAlert = false
    var errorMessage: String?
    
    private let useCase: DataManagementUseCaseProtocol
    
    init(useCase: DataManagementUseCaseProtocol) {
        self.useCase = useCase
    }
    
    func generateCSV() async {
        do {
            self.csvData = try await useCase.generateCSV()
            if self.csvData != nil {
                self.isShowingShareSheet = true
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func resetAllData() async {
        do {
            try await useCase.resetAllData()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}
