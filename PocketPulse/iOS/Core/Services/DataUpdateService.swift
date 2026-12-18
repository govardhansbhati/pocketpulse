//
//  DataUpdateService.swift
//  PocketPulse
//
//  Created by govardhan singh on 02/01/26.
//

import Foundation

@MainActor
protocol DataUpdateServiceProtocol: AnyObject {
    func transactionUpdates() -> AsyncStream<Void>
    func walletUpdates() -> AsyncStream<Void>
    func billUpdates() -> AsyncStream<Void>

    func notifyTransactionUpdated()
    func notifyWalletUpdated()
    func notifyBillUpdated()
}

@MainActor
final class DataUpdateService: DataUpdateServiceProtocol {
    static let shared = DataUpdateService()

    private var transactionContinuations: [UUID: AsyncStream<Void>.Continuation] = [:]
    private var walletContinuations: [UUID: AsyncStream<Void>.Continuation] = [:]
    private var billContinuations: [UUID: AsyncStream<Void>.Continuation] = [:]

    init() {}

    func transactionUpdates() -> AsyncStream<Void> {
        makeStream(storingIn: \.transactionContinuations)
    }

    func walletUpdates() -> AsyncStream<Void> {
        makeStream(storingIn: \.walletContinuations)
    }

    func billUpdates() -> AsyncStream<Void> {
        makeStream(storingIn: \.billContinuations)
    }

    func notifyTransactionUpdated() {
        broadcast(to: transactionContinuations)
    }

    func notifyWalletUpdated() {
        broadcast(to: walletContinuations)
    }

    func notifyBillUpdated() {
        broadcast(to: billContinuations)
    }

    private func makeStream(
        storingIn keyPath: ReferenceWritableKeyPath<DataUpdateService, [UUID: AsyncStream<Void>.Continuation]>
    ) -> AsyncStream<Void> {
        let id = UUID()
        return AsyncStream { continuation in
            self[keyPath: keyPath][id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { @MainActor [weak self] in
                    self?[keyPath: keyPath].removeValue(forKey: id)
                }
            }
        }
    }

    private func broadcast(to continuations: [UUID: AsyncStream<Void>.Continuation]) {
        for continuation in continuations.values {
            continuation.yield(())
        }
    }
}
