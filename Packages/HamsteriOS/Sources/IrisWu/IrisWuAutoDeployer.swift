//
//  IrisWuAutoDeployer.swift
//  小鸢吴语输入法Apple版后台自动部署器
//
//  用户在设置界面修改任意选项（拼音变体、注拼音字数、默认汉字标准、默认注解开关等）后，
//  防抖并串行在后台重新写入 custom.yaml 并触发 RIME 静默部署，无需手动点击「应用并重新部署」。
//

import Foundation
import HamsterKit
import OSLog

@MainActor
final class IrisWuAutoDeployer {
  static let shared = IrisWuAutoDeployer()

  private var debounceTask: Task<Void, Never>?
  private var isDeploying = false
  private var redeployPending = false
  private var pendingCallbacks: [(Bool) -> Void] = []

  private init() {}

  func scheduleDeploy(rimeViewModel: RimeViewModel, debounceMilliseconds: UInt64 = 500) {
    debounceTask?.cancel()
    debounceTask = Task { [weak self] in
      do {
        try await Task.sleep(nanoseconds: debounceMilliseconds * 1_000_000)
      } catch {
        return
      }
      guard !Task.isCancelled, let self = self else { return }
      self.startOrQueueDeploy(rimeViewModel: rimeViewModel)
    }
  }

  func flushIfPending(rimeViewModel: RimeViewModel) {
    guard debounceTask != nil else { return }
    debounceTask?.cancel()
    debounceTask = nil
    startOrQueueDeploy(rimeViewModel: rimeViewModel)
  }

  func deployNow(rimeViewModel: RimeViewModel, onComplete: ((Bool) -> Void)? = nil) {
    debounceTask?.cancel()
    debounceTask = nil
    if let onComplete = onComplete {
      pendingCallbacks.append(onComplete)
    }
    startOrQueueDeploy(rimeViewModel: rimeViewModel)
  }

  private func startOrQueueDeploy(rimeViewModel: RimeViewModel) {
    if isDeploying {
      redeployPending = true
      return
    }
    isDeploying = true
    Task { @MainActor [weak self] in
      await self?.runDeployLoop(rimeViewModel: rimeViewModel)
    }
  }

  private func runDeployLoop(rimeViewModel: RimeViewModel) async {
    while true {
      let currentSettings = IrisWuSettingsStore.load()
      do {
        try IrisWuRimeConfigWriter.writeUserConfig(currentSettings)
      } catch {
        Logger.statistics.error("IrisWuAutoDeployer writeUserConfig error: \(error.localizedDescription)")
      }

      let ok = await rimeViewModel.rimeDeploySilently()

      if redeployPending {
        redeployPending = false
        continue
      }

      isDeploying = false
      let callbacks = pendingCallbacks
      pendingCallbacks.removeAll()
      for callback in callbacks {
        callback(ok)
      }
      return
    }
  }
}
