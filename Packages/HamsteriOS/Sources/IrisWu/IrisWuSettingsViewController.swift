//
//  IrisWuSettingsViewController.swift
//  小鸢吴语输入法Apple版设置页控制器
//
//  设置变更即时持久化（AppGroup UserDefaults）并即时生成 wugniu_suwu.custom.yaml；
//  「应用并重新部署」触发 RIME 部署（部署流程会自动把 sandbox 同步到 AppGroup 供键盘使用）。
//

import Combine
import HamsterKit
import HamsterUIKit
import OSLog
import ProgressHUD
import UIKit

class IrisWuSettingsViewController: NibLessViewController {
  private let rimeViewModel: RimeViewModel
  private var settings = IrisWuSettingsStore.load()

  init(rimeViewModel: RimeViewModel) {
    self.rimeViewModel = rimeViewModel
    super.init()
  }

  override func loadView() {
    title = IrisWuL10n.pageTitle
    let rootView = IrisWuSettingsRootView(settings: settings)
    rootView.onSettingsChanged = { [weak self] newSettings in
      guard let self = self else { return }
      self.settings = newSettings
      IrisWuSettingsStore.save(newSettings)
      do {
        try IrisWuRimeConfigWriter.writeUserConfig(newSettings)
      } catch {
        Logger.statistics.error("iriswu write wugniu_suwu.custom.yaml error: \(error.localizedDescription)")
      }
    }
    rootView.onApply = { [weak self] in
      self?.applySettings()
    }
    view = rootView
  }

  /// 应用设置并重新部署 RIME（部署完成后自动同步到 AppGroup，键盘下次启动生效）
  private func applySettings() {
    do {
      try IrisWuRimeConfigWriter.writeUserConfig(settings)
    } catch {
      Logger.statistics.error("iriswu write wugniu_suwu.custom.yaml error: \(error.localizedDescription)")
    }

    Task { @MainActor in
      await self.rimeViewModel.rimeDeploy()
    }
  }
}
