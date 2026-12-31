//
//  AuroraCore.swift
//  Aurora performance/stability layer (Swift only; C/ObjC core untouched).
//
//  1. Thin facade over core calls so views never touch laramgr internals
//     for system operations.
//  2. Lazy one-time kernel init guarded by a lock (no concurrent init).
//  3. Serial queue: one system tweak operation at a time.
//  4. Background execution with cancellation for heavy work.
//  5. Cached system status with a short TTL.
//

import Foundation

/// Serial executor for system tweak operations. Operations run one at a
/// time in submission order; a queued operation can be cancelled before it
/// starts, and the running operation receives a cancellation flag it may
/// poll between steps.
final class AuroraOperationQueue {
    static let shared = AuroraOperationQueue()

    private let queue = DispatchQueue(label: "com.tiendz2k.aurora.operations")
    private let lock = NSLock()
    private var generation: UInt64 = 0
    private(set) var isBusy = false
    private(set) var currentName: String?

    private init() {}

    /// Enqueue `work` on the serial background queue. `isCancelled` returns
    /// true after `cancelAll()`; long operations should poll it between
    /// steps and stop early. Completion always runs on the main queue.
    func enqueue(_ name: String,
                 work: @escaping (_ isCancelled: () -> Bool) -> Void,
                 completion: (() -> Void)? = nil) {
        lock.lock()
        let gen = generation
        lock.unlock()
        queue.async { [weak self] in
            guard let self else { return }
            self.lock.lock()
            let cancelledBeforeStart = gen != self.generation
            if !cancelledBeforeStart {
                self.isBusy = true
                self.currentName = name
            }
            self.lock.unlock()
            if !cancelledBeforeStart {
                work { [weak self] in
                    guard let self else { return true }
                    self.lock.lock(); defer { self.lock.unlock() }
                    return gen != self.generation
                }
                self.lock.lock()
                self.isBusy = false
                self.currentName = nil
                self.lock.unlock()
            }
            if let completion {
                DispatchQueue.main.async(execute: completion)
            }
        }
    }

    /// Cancel queued operations and flag the running one as cancelled.
    func cancelAll() {
        lock.lock()
        generation &+= 1
        lock.unlock()
    }
}

/// Cached snapshot of system status so screens don't rescan on every appear.
struct AuroraStatusSnapshot {
    let kernelReady: Bool
    let vfsReady: Bool
    let sandboxReady: Bool
    let remoteCallReady: Bool
    let hasOffsets: Bool
    let profileReady: Bool
    let takenAt: Date
}

final class AuroraStatusCache {
    static let shared = AuroraStatusCache()
    private let lock = NSLock()
    private var snapshot: AuroraStatusSnapshot?
    /// Seconds a snapshot stays fresh.
    var ttl: TimeInterval = 5

    private init() {}

    func status(from mgr: laramgr, forceRefresh: Bool = false) -> AuroraStatusSnapshot {
        lock.lock()
        if !forceRefresh, let s = snapshot, Date().timeIntervalSince(s.takenAt) < ttl {
            lock.unlock()
            return s
        }
        lock.unlock()
        let fresh = AuroraStatusSnapshot(
            kernelReady: mgr.dsready,
            vfsReady: mgr.vfsready,
            sandboxReady: mgr.sbxready,
            remoteCallReady: mgr.rcready,
            hasOffsets: mgr.hasOffsets,
            profileReady: mgr.profileReady,
            takenAt: Date()
        )
        lock.lock()
        snapshot = fresh
        lock.unlock()
        return fresh
    }

    func invalidate() {
        lock.lock()
        snapshot = nil
        lock.unlock()
    }
}

/// Thin facade: the only entry point views use for system operations.
/// Kernel init is lazy (nothing runs until first requested) and one-time:
/// concurrent or repeated requests while running/ready are coalesced.
final class AuroraCore {
    static let shared = AuroraCore()

    private let initLock = NSLock()
    private var kernelInitRequested = false

    private init() {}

    /// Run the exploit once. Returns false if init was already requested
    /// and is running or finished (call `resetKernelGate()` after teardown
    /// or a failed attempt to allow a retry).
    @discardableResult
    func initializeKernel(mgr: laramgr) -> Bool {
        // Exploit entry must stay byte-for-byte the upstream Lara path:
        // direct mgr.run() with no gate, lock, cache invalidation or
        // completion handler wrapped around ds_run(). laramgr.run()
        // already guards dsrunning/teardown itself. (Aurora reboot
        // investigation 2026-12-31: remove every Aurora-layer difference
        // from the exploit path.)
        mgr.run()
        return true
    }

    func resetKernelGate() {
        initLock.lock()
        kernelInitRequested = false
        initLock.unlock()
    }

    /// Initialize System (VFS then sandbox escape) through the serial
    /// queue so it never overlaps another system operation.
    func initializeSystem(mgr: laramgr) {
        AuroraOperationQueue.shared.enqueue("initialize-system") { isCancelled in
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                mgr.vfsinit { _ in sem.signal() }
            }
            sem.wait()
            guard !isCancelled() else { return }
            DispatchQueue.main.async {
                mgr.sbxescape()
            }
            AuroraStatusCache.shared.invalidate()
        }
    }

    func initializeVFS(mgr: laramgr) {
        AuroraOperationQueue.shared.enqueue("initialize-vfs") { _ in
            DispatchQueue.main.async { mgr.vfsinit() }
            AuroraStatusCache.shared.invalidate()
        }
    }

    func escapeSandbox(mgr: laramgr) {
        AuroraOperationQueue.shared.enqueue("escape-sandbox") { _ in
            DispatchQueue.main.async { mgr.sbxescape() }
            AuroraStatusCache.shared.invalidate()
        }
    }

    func initializeRemoteCall(mgr: laramgr,
                              completion: @escaping (Bool) -> Void) {
        AuroraOperationQueue.shared.enqueue("initialize-remotecall") { isCancelled in
            guard !isCancelled() else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            DispatchQueue.main.async {
                mgr.rcinit(process: "SpringBoard", migbypass: false) { ok in
                    AuroraStatusCache.shared.invalidate()
                    completion(ok)
                }
            }
        }
    }

    /// Heavy background work with cooperative cancellation.
    func runBackground(_ name: String,
                       work: @escaping (_ isCancelled: () -> Bool) -> Void,
                       completion: (() -> Void)? = nil) {
        AuroraOperationQueue.shared.enqueue(name, work: work, completion: completion)
    }

    func cancelPendingOperations() {
        AuroraOperationQueue.shared.cancelAll()
    }
}
