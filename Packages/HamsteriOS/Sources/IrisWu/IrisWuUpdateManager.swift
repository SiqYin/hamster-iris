//
//  IrisWuUpdateManager.swift
//  小鸢吴语输入法Apple版应用启动版本更新检测与通知提醒
//
//  功能：
//  1. 每次用户打开/回到 App（sceneDidBecomeActive）时自动检查 GitHub Releases 最新版本；
//  2. 若存在更高版本且未被当前新版本期间「暂不更新」忽略，则弹出本地化提示窗（更新 / 暂不更新）；
//  3. 点击「暂不更新」记录该版本号，在有更新版本发布前不再重复弹窗；出现更高版本时自动再次提醒；
//  4. 点击「更新」或点击更新通知，自动跳转至 GitHub 对应 Release 页面供下载；
//  5. 具备推送/本地通知权限时，对新版本默认发送一条本地更新通知。
//

import Foundation
import HamsterKit
import OSLog
import UIKit
import UserNotifications

public final class IrisWuUpdateManager: NSObject {
  public static let shared = IrisWuUpdateManager()

  private let repoOwner = "SiqYin"
  private let repoName = "hamster-iris"

  private var isChecking = false
  private weak var activeAlert: UIAlertController?

  override private init() {
    super.init()
  }

  /// 在 App 启动完成时配置通知代理并请求通知权限
  public func configureNotifications() {
    let center = UNUserNotificationCenter.current()
    center.delegate = self
    center.requestAuthorization(options: [.alert, .sound, .badge]) { _, error in
      if let error = error {
        Logger.statistics.debug("iriswu notification auth error: \(error.localizedDescription)")
      }
    }
  }

  /// 每次用户打开 / 切换回主 App 时执行一轮版本检测
  public func checkOnAppActive(from window: UIWindow?) {
    guard !isChecking else { return }
    isChecking = true

    Task { [weak self, weak window] in
      guard let self = self else { return }
      defer {
        Task { @MainActor in
          self.isChecking = false
        }
      }

      guard let release = await self.fetchLatestRelease() else { return }
      let currentVersion = self.currentAppVersion()
      let remoteVersion = Self.normalizeVersion(release.version)

      guard Self.compareVersions(remoteVersion, currentVersion) > 0 else { return }

      let dismissed = Self.normalizeVersion(IrisWuSettingsStore.dismissedUpdateVersion())
      if !dismissed.isEmpty && Self.compareVersions(remoteVersion, dismissed) <= 0 {
        return
      }

      await self.postUpdateNotificationIfAuthorized(version: remoteVersion, releaseURL: release.url)

      await MainActor.run { [weak self, weak window] in
        guard let self = self, let window = window else { return }
        self.presentUpdateAlert(version: remoteVersion, releaseURL: release.url, in: window)
      }
    }
  }

  // MARK: - Alert & Notification

  @MainActor
  private func presentUpdateAlert(version: String, releaseURL: URL, in window: UIWindow) {
    guard activeAlert == nil else { return }
    guard let presenter = Self.topViewController(from: window.rootViewController) else { return }
    // 避免覆盖系统已有 Alert
    if presenter is UIAlertController { return }

    let alert = UIAlertController(
      title: IrisWuL10n.updateFoundTitle,
      message: IrisWuL10n.updateFoundMessage(version: version),
      preferredStyle: .alert
    )
    alert.addAction(UIAlertAction(title: IrisWuL10n.updateActionLater, style: .cancel) { _ in
      IrisWuSettingsStore.setDismissedUpdateVersion(version)
    })
    alert.addAction(UIAlertAction(title: IrisWuL10n.updateActionNow, style: .default) { _ in
      UIApplication.shared.open(releaseURL)
    })

    activeAlert = alert
    presenter.present(alert, animated: true)
  }

  private func postUpdateNotificationIfAuthorized(version: String, releaseURL: URL) async {
    let notified = Self.normalizeVersion(IrisWuSettingsStore.notifiedUpdateVersion())
    if notified == version { return }

    let center = UNUserNotificationCenter.current()
    let settings = await center.notificationSettings()
    let allowed: Bool = {
      switch settings.authorizationStatus {
      case .authorized, .provisional, .ephemeral:
        return true
      default:
        return false
      }
    }()
    guard allowed else { return }

    let content = UNMutableNotificationContent()
    content.title = IrisWuL10n.updateNotificationTitle
    content.body = IrisWuL10n.updateNotificationBody(version: version)
    content.sound = .default
    content.userInfo = ["releaseURL": releaseURL.absoluteString]

    let request = UNNotificationRequest(
      identifier: "iriswu.update.\(version)",
      content: content,
      trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
    )
    do {
      try await center.add(request)
      IrisWuSettingsStore.setNotifiedUpdateVersion(version)
    } catch {
      Logger.statistics.debug("iriswu schedule update notification error: \(error.localizedDescription)")
    }
  }

  // MARK: - Network Fetch (REST API + Redirect Fallback)

  private struct ReleaseInfo {
    let version: String
    let url: URL
  }

  private func fetchLatestRelease() async -> ReleaseInfo? {
    if let apiInfo = await fetchViaGitHubAPI() {
      return apiInfo
    }
    return await fetchViaWebRedirect()
  }

  private func fetchViaGitHubAPI() async -> ReleaseInfo? {
    guard let url = URL(string: "https://api.github.com/repos/\(repoOwner)/\(repoName)/releases/latest") else {
      return nil
    }
    var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
    req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
    req.setValue("IrisWu-iOS/\(currentAppVersion())", forHTTPHeaderField: "User-Agent")

    do {
      let (data, response) = try await URLSession.shared.data(for: req)
      guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
        return nil
      }
      guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
            let tag = json["tag_name"] as? String
      else {
        return nil
      }
      let htmlUrlStr = (json["html_url"] as? String)
        ?? "https://github.com/\(repoOwner)/\(repoName)/releases/tag/\(tag)"
      guard let releaseURL = URL(string: htmlUrlStr) else { return nil }
      return ReleaseInfo(version: tag, url: releaseURL)
    } catch {
      return nil
    }
  }

  private func fetchViaWebRedirect() async -> ReleaseInfo? {
    guard let url = URL(string: "https://github.com/\(repoOwner)/\(repoName)/releases/latest") else {
      return nil
    }
    var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
    req.httpMethod = "HEAD"
    req.setValue("IrisWu-iOS/\(currentAppVersion())", forHTTPHeaderField: "User-Agent")

    let delegate = RedirectCaptureDelegate()
    let session = URLSession(configuration: .ephemeral, delegate: delegate, delegateQueue: nil)
    defer { session.invalidateAndCancel() }

    do {
      let (_, response) = try await session.data(for: req)
      let redirectedURL = delegate.capturedLocation
        ?? (response as? HTTPURLResponse)?.url
      guard let finalURL = redirectedURL,
            finalURL.path.contains("/releases/tag/")
      else {
        return nil
      }
      let tag = finalURL.lastPathComponent
      guard !tag.isEmpty, tag != "latest" else { return nil }
      return ReleaseInfo(version: tag, url: finalURL)
    } catch {
      return nil
    }
  }

  // MARK: - Version Helpers

  private func currentAppVersion() -> String {
    let raw = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.0"
    return Self.normalizeVersion(raw)
  }

  static func normalizeVersion(_ raw: String) -> String {
    var trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("v") || trimmed.hasPrefix("V") {
      trimmed.removeFirst()
    }
    if let dashIdx = trimmed.firstIndex(of: "-") {
      trimmed = String(trimmed[..<dashIdx])
    }
    return trimmed
  }

  static func compareVersions(_ lhsRaw: String, _ rhsRaw: String) -> Int {
    let lhs = normalizeVersion(lhsRaw).split(separator: ".").map { Int($0) ?? 0 }
    let rhs = normalizeVersion(rhsRaw).split(separator: ".").map { Int($0) ?? 0 }
    let count = max(lhs.count, rhs.count)
    for i in 0 ..< count {
      let a = i < lhs.count ? lhs[i] : 0
      let b = i < rhs.count ? rhs[i] : 0
      if a != b {
        return a > b ? 1 : -1
      }
    }
    return 0
  }

  @MainActor
  private static func topViewController(from root: UIViewController?) -> UIViewController? {
    guard let root = root else { return nil }
    if let nav = root as? UINavigationController {
      return topViewController(from: nav.visibleViewController)
    }
    if let tab = root as? UITabBarController {
      return topViewController(from: tab.selectedViewController)
    }
    if let presented = root.presentedViewController {
      return topViewController(from: presented)
    }
    return root
  }
}

// MARK: - UNUserNotificationCenterDelegate

extension IrisWuUpdateManager: UNUserNotificationCenterDelegate {
  public func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    completionHandler([.banner, .sound])
  }

  public func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let urlString = response.notification.request.content.userInfo["releaseURL"] as? String,
       let url = URL(string: urlString)
    {
      DispatchQueue.main.async {
        UIApplication.shared.open(url)
      }
    }
    completionHandler()
  }
}

private final class RedirectCaptureDelegate: NSObject, URLSessionTaskDelegate {
  var capturedLocation: URL?

  func urlSession(
    _ session: URLSession,
    task: URLSessionTask,
    willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest,
    completionHandler: @escaping (URLRequest?) -> Void
  ) {
    capturedLocation = request.url
    completionHandler(nil)
  }
}
