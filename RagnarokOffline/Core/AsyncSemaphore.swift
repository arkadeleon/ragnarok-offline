//
//  AsyncSemaphore.swift
//  RagnarokOffline
//
//  Created by Leon Li on 2026/12/17.
//

import Foundation

actor AsyncSemaphore {
    private var value: Int
    private var waiters: [(id: UUID, continuation: CheckedContinuation<Void, any Error>)] = []

    init(value: Int) {
        self.value = value
    }

    func wait() async throws {
        try Task.checkCancellation()

        if value > 0 {
            value -= 1
            return
        }

        let waiterID = UUID()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
                enqueueWaiter(id: waiterID, continuation: continuation)
            }
        } onCancel: {
            Task {
                await self.cancelWaiter(id: waiterID)
            }
        }
    }

    func signal() {
        if !waiters.isEmpty {
            let waiter = waiters.removeFirst()
            waiter.continuation.resume()
        } else {
            value += 1
        }
    }

    func withPermit<T>(isolation: isolated (any Actor)? = #isolation, _ operation: () async throws -> T) async throws -> T {
        try await wait()
        do {
            let result = try await operation()
            await signal()
            return result
        } catch {
            await signal()
            throw error
        }
    }

    private func enqueueWaiter(id: UUID, continuation: CheckedContinuation<Void, any Error>) {
        if Task.isCancelled {
            continuation.resume(throwing: CancellationError())
        } else if value > 0 {
            value -= 1
            continuation.resume()
        } else {
            waiters.append((id: id, continuation: continuation))
        }
    }

    private func cancelWaiter(id: UUID) {
        if let index = waiters.firstIndex(where: { $0.id == id }) {
            let waiter = waiters.remove(at: index)
            waiter.continuation.resume(throwing: CancellationError())
        }
    }
}
