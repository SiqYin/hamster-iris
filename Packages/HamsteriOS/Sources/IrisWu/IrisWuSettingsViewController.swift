//
//  IrisWuSettingsViewController.swift
//  小鸢吴语输入法Apple版设置页控制器
//
//  设置变更实时持久化（AppGroup UserDefaults），即时写入 wugniu_suwu.custom.yaml / wugniu_lumozy.custom.yaml，
//  并通过 IrisWuAutoDeployer 在后台防抖静默部署至 RIME 与 AppGroup，无需点击额外应用按钮。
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
  private var rootSettingsView: IrisWuSettingsRootView?

  init(rimeViewModel: RimeViewModel) {
    self.rimeViewModel = rimeViewModel
    super.init()
  }

  override func loadView() {
    title = IrisWuL10n.pageTitle
    let rootView = IrisWuSettingsRootView(settings: settings)
    rootView.onSettingsChanged = { [weak self] newSettings in
      self?.handleSettingsChanged(newSettings)
    }
    rootView.onResetFactory = { [weak self] in
      self?.confirmResetFactoryDefaults()
    }
    rootSettingsView = rootView
    view = rootView
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    view.endEditing(true)
    IrisWuAutoDeployer.shared.flushIfPending(rimeViewModel: rimeViewModel)
  }

  private func handleSettingsChanged(_ rawNewSettings: IrisWuSettings) {
    let previous = settings
    let newSettings = rawNewSettings.normalized()
    settings = newSettings

    IrisWuSettingsStore.save(newSettings)
    do {
      try IrisWuRimeConfigWriter.writeUserConfig(newSettings)
    } catch {
      Logger.statistics.error("iriswu write custom yaml error: \(error.localizedDescription)")
    }

    if !previous.hasSameRimeConfig(as: newSettings) {
      IrisWuAutoDeployer.shared.scheduleDeploy(rimeViewModel: rimeViewModel)
    }
  }

  private func confirmResetFactoryDefaults() {
    let alert = UIAlertController(
      title: IrisWuL10n.resetConfirmTitle,
      message: IrisWuL10n.resetConfirmMessage,
      preferredStyle: .alert
    )
    alert.addAction(UIAlertAction(title: IrisWuL10n.cancelAction, style: .cancel))
    alert.addAction(UIAlertAction(title: IrisWuL10n.resetConfirmAction, style: .destructive) { [weak self] _ in
      self?.performFactoryReset()
    })
    present(alert, animated: true)
  }

  private func performFactoryReset() {
    let factory = IrisWuSettings()
    settings = factory
    IrisWuSettingsStore.save(factory)
    IrisWuSettingsStore.bumpSessionDefaultsVersion()
    do {
      try IrisWuRimeConfigWriter.writeUserConfig(factory)
    } catch {
      Logger.statistics.error("iriswu reset write custom yaml error: \(error.localizedDescription)")
    }

    rootSettingsView?.applySettings(factory, animated: true)
    IrisWuAutoDeployer.shared.deployNow(rimeViewModel: rimeViewModel) { ok in
      if ok {
        Task { @MainActor in
          await ProgressHUD.success(IrisWuL10n.resetDoneBanner, interaction: false, delay: 1.5)
        }
      }
    }
  }
}
