//
//  AppDI.swift
//  PocketPulse
//
//  Created by govardhan singh on 02/01/26.
//

import Observation
import SwiftData
import SwiftUI

/// The central Dependency Injection container for the application.
/// Holds the `ModelContainer`, core coordinators, shared services, and factory builders.
@Observable
@MainActor
final class AppDI {

    // MARK: - Core Dependencies

    /// The SwiftData ModelContainer.
    let modelContainer: ModelContainer

    /// The NavigationCoordinator managing root app flow.
    let navigationCoordinator: NavigationCoordinator

    /// Shared data update event stream service.
    let dataUpdateService: DataUpdateServiceProtocol

    /// Shared transaction detection manager.
    let transactionDetectionManager: TransactionDetectionManager

    /// Profile ViewModel injected into the SwiftUI environment.
    let profileViewModel: ProfileViewModel

    // MARK: - Initialization

    init(
        container: ModelContainer,
        dataUpdateService: DataUpdateServiceProtocol? = nil,
        transactionDetectionManager: TransactionDetectionManager? = nil
    ) {
        self.modelContainer = container
        self.navigationCoordinator = NavigationCoordinator()
        self.dataUpdateService = dataUpdateService ?? DataUpdateService.shared
        self.transactionDetectionManager = transactionDetectionManager ?? TransactionDetectionManager.shared

        let profileService = ProfileService()
        let profileUseCase = ProfileUseCase(service: profileService)
        self.profileViewModel = ProfileViewModel(useCase: profileUseCase)
    }

    /// Returns the main ModelContext from the container.
    var mainContext: ModelContext {
        modelContainer.mainContext
    }

    // MARK: - Service & Shared UseCase Builders

    func makeAccountsService(context: ModelContext) -> AccountsServiceProtocol {
        AccountsService(context: context)
    }

    func makeCardsService(context: ModelContext) -> CardsServiceProtocol {
        CardsService(context: context)
    }

    func makeTransactionsService(context: ModelContext) -> TransactionsServiceProtocol {
        TransactionsService(context: context)
    }

    func makeBillService(context: ModelContext) -> BillServiceProtocol {
        BillService(context: context)
    }

    func makeNotificationService(context: ModelContext) -> NotificationServiceProtocol {
        NotificationService(context: context)
    }

    func makeTransactionUseCase(context: ModelContext) -> TransactionUseCaseProtocol {
        TransactionUseCase(
            service: makeTransactionsService(context: context),
            accountService: makeAccountsService(context: context),
            cardService: makeCardsService(context: context)
        )
    }

    func makeDataManagementUseCase(context: ModelContext) -> DataManagementUseCaseProtocol {
        DataManagementUseCase(
            transactionsService: makeTransactionsService(context: context),
            accountsService: makeAccountsService(context: context),
            cardsService: makeCardsService(context: context),
            billService: makeBillService(context: context)
        )
    }

    // MARK: - Feature Factories

    func homeFactory(context: ModelContext) -> HomeFactory {
        HomeFactory(appDI: self, context: context)
    }

    func walletFactory(context: ModelContext) -> WalletFactory {
        WalletFactory(appDI: self, context: context)
    }

    func billFactory(context: ModelContext) -> BillFactory {
        BillFactory(appDI: self, context: context)
    }

    func staticsFactory(context: ModelContext) -> StaticsFactory {
        StaticsFactory(appDI: self, context: context)
    }

    func transactionFactory(context: ModelContext) -> TransactionFactory {
        TransactionFactory(appDI: self, context: context)
    }

    func profileFactory(context: ModelContext) -> ProfileFactory {
        ProfileFactory(appDI: self, context: context)
    }

    func notificationFactory(context: ModelContext) -> NotificationFactory {
        NotificationFactory(appDI: self, context: context)
    }

    // MARK: - Static Builders

    /// Builds an in-memory `AppDI` instance suitable for SwiftUI Previews.
    static func preview() -> AppDI {
        let container = (try? buildInMemoryModelContainer()) ?? makeSafeContainer().0
        return AppDI(container: container)
    }

    /// Attempts to build the default persistent ModelContainer.
    static func buildDefaultDBModelContainer() throws -> ModelContainer {
        let schema = Schema(versionedSchema: PocketPulseLatestSchema.self)
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        return try ModelContainer(
            for: schema,
            migrationPlan: PocketPulseMigrationPlan.self,
            configurations: [modelConfiguration]
        )
    }

    /// Builds an in-memory ModelContainer for fallback or preview scenarios.
    static func buildInMemoryModelContainer(schemaType: any VersionedSchema.Type = PocketPulseLatestSchema.self)
    throws -> ModelContainer {
        let schema = Schema(versionedSchema: schemaType)
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: schema,
            migrationPlan: PocketPulseMigrationPlan.self,
            configurations: [modelConfiguration]
        )
    }

    /// Attempts to build the persistent container, falling back to in-memory on failure.
    ///
    /// - Returns: A tuple containing the created `ModelContainer` and an optional `AppError` if a fallback occurred.
    static func makeSafeContainer() -> (ModelContainer, AppError?) {
        let environment = AppConfiguration.currentEnvironment

        print("🌍 App Environment: \(environment)")

        switch environment {
        case .demo:
            print("🚀 Launching in Demo Mode with Mock Data")
            do {
                let memoryContainer = try AppDI.buildInMemoryModelContainer(schemaType: PocketPulseMockSchema.self)
                MockDataSeeder.seed(context: memoryContainer.mainContext)
                return (memoryContainer, nil)
            } catch {
                fatalError("Failed to create Demo Mode container: \(error)")
            }

        case .debug:
            print("🐞 Launching in Development Mode (PocketPulse-Dev.store)")
            return makePersistentContainer(storeName: "PocketPulse-Dev.store", schemaType: PocketPulseDevSchema.self)

        case .production:
            print("🏭 Launching in Production Mode")
            return makePersistentContainer(storeName: nil, schemaType: PocketPulseProdSchema.self)
        }
    }

    /// Helper to create persistent container with specific store name and schema.
    private static func makePersistentContainer(
        storeName: String?,
        schemaType: any VersionedSchema.Type
    ) -> (ModelContainer, AppError?) {
        do {
            let schema = Schema(versionedSchema: schemaType)

            let modelConfiguration: ModelConfiguration
            if let storeName = storeName,
               let appSupport = FileManager.default.urls(
                   for: .applicationSupportDirectory,
                   in: .userDomainMask
               ).first {
                let url = appSupport.appendingPathComponent(storeName)
                modelConfiguration = ModelConfiguration(schema: schema, url: url)
            } else {
                modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            }

            let container = try ModelContainer(
                for: schema,
                migrationPlan: PocketPulseMigrationPlan.self,
                configurations: [modelConfiguration]
            )
            return (container, nil)
        } catch {
            print(AppStrings.Error.criticalStorageFailure(error.localizedDescription))
            let appErr = AppError.storage(message: error.localizedDescription)

            if let memoryContainer = try? AppDI.buildInMemoryModelContainer(schemaType: PocketPulseLatestSchema.self) {
                return (memoryContainer, appErr)
            } else {
                fatalError(AppStrings.Error.criticalInMemoryFallbackFailure(error.localizedDescription))
            }
        }
    }
}
