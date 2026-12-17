//
//  IrisLumozyAssist.swift
//  小鸢吴语输入法Apple版 拼音文宿主智能辅助
//
//  将原拼音文方案（wugniu_lumozy）中的宿主交互能力迁入小鸢输入法自身：
//  - 句首自动大写并实时驱动虚拟键盘 Shift（lumozyAutoCap）
//  - 选词上屏与标点后自动加空格（lumozyAutoSpace）
//  - 误按一次空格自动识别并回缩（75ms 闪回提示），第二次起正常空格（lumozySmartSpaceFix）
//  - 输入标点自动回吃前导空格（lumozyPunctEatSpace）
//

import Foundation
import HamsterKit
import UIKit

@MainActor
public final class IrisLumozyAssist {
  private weak var controller: KeyboardInputViewController?

  private var autoSpacePending = false
  public var manualCapsOverride = false

  private var flashSpaceWorkItem: DispatchWorkItem?
  private var flashSpaceActive = false
  private var flashSpaceToken = 0
  private let flashDelaySeconds: TimeInterval = 0.075

  private static let eatSpaceBeforePuncts: Set<String> = [
    ",", ".", "!", "?", ";", ":", ")", "]", "}", "»", "›", "…",
    "%", "‰", "°", "’", "”",
    "，", "。", "！", "？", "；", "：", "、", "）", "】", "》", "」", "』",
  ]

  private static let autoSpaceAfterPuncts: Set<String> = [
    ",", ".", "!", "?", ";", ":", "…",
  ]

  private static let decimalOrTimePuncts: Set<String> = [
    ".", ":",
  ]

  private static let openingWrappers: Set<String> = [
    "(", "[", "{", "«", "‹", "“", "‘",
  ]

  private static let closingWrappers: Set<String> = [
    ")", "]", "}", "»", "›", "”", "’",
  ]

  private static let sentenceEndPuncts: Set<Character> = [
    ".", "!", "?", "。", "！", "？", "…",
  ]

  private static let ignorableTrailingClosers: Set<Character> = [
    "\"", "'", "”", "’", ")", "]", "}", "»", "›",
  ]

  public init(controller: KeyboardInputViewController) {
    self.controller = controller
  }

  /// 当前是否处于「吴语拼音文 + 非西文模式 + 中文主键盘」下
  public var isActive: Bool {
    guard let controller = controller else { return false }
    return controller.rimeContext.isLumozyActive &&
      !controller.rimeContext.asciiMode &&
      controller.keyboardContext.keyboardType.isChinesePrimaryKeyboard
  }

  public func resetState() {
    cancelPendingFlashTimerOnly()
    flashSpaceActive = false
    autoSpacePending = false
    manualCapsOverride = false
  }

  public func onFocusOrCursorChanged(userInputEmpty: Bool) {
    cancelPendingFlashTimerOnly()
    flashSpaceActive = false
    autoSpacePending = false
    manualCapsOverride = false
    refreshAutoCap(userInputEmpty: userInputEmpty)
  }

  public func onManualCapsChanged(newCase: KeyboardCase) {
    guard isActive else { return }
    manualCapsOverride = true
  }

  /// 根据光标前文判断是否位于句首，驱动虚拟键盘大小写状态（仅切换 .lowercased / .uppercased，尊重 .capsLocked）
  public func refreshAutoCap(userInputEmpty: Bool) {
    guard let controller = controller else { return }
    guard isActive else { return }
    let settings = IrisWuSettingsStore.load()
    guard settings.lumozyAutoCap else { return }
    guard userInputEmpty, !manualCapsOverride else { return }
    guard controller.rimeContext.isComposingEmpty else { return }

    if controller.keyboardContext.keyboardType.isChinesePrimaryKeyboard(.capsLocked) {
      return
    }

    let before = controller.textDocumentProxy.documentContextBeforeInput ?? ""
    let sentenceStart = Self.isSentenceStart(before: before)
    let targetCase: KeyboardCase = sentenceStart ? .uppercased : .lowercased
    let targetType: KeyboardType = .chinese(targetCase)
    if controller.keyboardContext.keyboardType != targetType {
      controller.keyboardContext.setKeyboardType(targetType)
    }
  }

  /// 空闲态按下空格：若处于词后自动空格等待窗口且开启误触修复，先向右闪一格并于 75ms 后退回。
  public func onIdleSpacePressed() -> Bool {
    guard let controller = controller else { return false }
    guard isActive, controller.rimeContext.isComposingEmpty else { return false }

    cancelFlashIfNeeded()

    let settings = IrisWuSettingsStore.load()
    let proxy = controller.textDocumentProxy
    let before = proxy.documentContextBeforeInput ?? ""

    if autoSpacePending && settings.lumozySmartSpaceFix && before.hasSuffix(" ") {
      autoSpacePending = false
      manualCapsOverride = false

      proxy.insertText(" ")
      flashSpaceActive = true
      flashSpaceToken &+= 1
      let token = flashSpaceToken

      let work = DispatchWorkItem { [weak self] in
        guard let self = self else { return }
        guard token == self.flashSpaceToken, self.flashSpaceActive else { return }
        self.flashSpaceActive = false
        if let currentProxy = self.controller?.textDocumentProxy,
           (currentProxy.documentContextBeforeInput ?? "").hasSuffix(" ")
        {
          currentProxy.deleteBackward()
        }
        self.refreshAutoCap(userInputEmpty: true)
      }
      flashSpaceWorkItem = work
      DispatchQueue.main.asyncAfter(deadline: .now() + flashDelaySeconds, execute: work)
      return true
    }

    autoSpacePending = false
    manualCapsOverride = false
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.refreshAutoCap(userInputEmpty: self.controller?.rimeContext.isComposingEmpty ?? true)
    }
    return false
  }

  public func cancelFlashIfNeeded() {
    cancelPendingFlashTimerOnly()
    guard flashSpaceActive else { return }
    flashSpaceActive = false
    if let proxy = controller?.textDocumentProxy,
       (proxy.documentContextBeforeInput ?? "").hasSuffix(" ")
    {
      proxy.deleteBackward()
    }
  }

  /// 处理 Rime 上屏字符串：按开关附加词间空格并触发句首大写刷新。
  public func handleCommitString(_ rawText: String, insert: (String) -> Void) {
    cancelFlashIfNeeded()

    guard let controller = controller, isActive, !rawText.isEmpty else {
      autoSpacePending = false
      insert(rawText)
      return
    }

    if rawText.count == 1, handleIdlePunctuation(rawText) {
      return
    }

    let settings = IrisWuSettingsStore.load()
    if settings.lumozyAutoSpace && Self.shouldAutoSpaceAfterWord(rawText) {
      let after = controller.textDocumentProxy.documentContextAfterInput ?? ""
      if after.first == " " {
        autoSpacePending = false
        insert(rawText)
      } else {
        autoSpacePending = true
        insert(rawText + " ")
      }
    } else {
      autoSpacePending = false
      insert(rawText)
    }

    manualCapsOverride = false
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.refreshAutoCap(userInputEmpty: self.controller?.rimeContext.isComposingEmpty ?? true)
    }
  }

  /// 处理空闲态单字符标点：按开关自动回吃前导空格并在句逗等标点后补齐空格。
  public func handleIdlePunctuation(_ punct: String) -> Bool {
    guard let controller = controller else { return false }
    guard isActive, controller.rimeContext.isComposingEmpty, punct.count == 1 else { return false }
    guard Self.isHandledPunctuation(punct) else { return false }

    cancelFlashIfNeeded()

    let settings = IrisWuSettingsStore.load()
    let proxy = controller.textDocumentProxy
    let before = proxy.documentContextBeforeInput ?? ""
    let after = proxy.documentContextAfterInput ?? ""

    let isClosingQuote: Bool = {
      guard punct == "\"" else { return false }
      let count = before.reduce(into: 0) { acc, ch in
        if ch == "\"" { acc += 1 }
      }
      return count % 2 == 1
    }()

    let shouldEatBefore =
      Self.eatSpaceBeforePuncts.contains(punct) ||
      isClosingQuote

    var ateSpace = false
    if shouldEatBefore && settings.lumozyPunctEatSpace && before.hasSuffix(" ") {
      proxy.deleteBackward()
      ateSpace = true
    }

    let effectiveBefore = ateSpace ? String(before.dropLast()) : before

    let isOpening: Bool = Self.openingWrappers.contains(punct) || (punct == "\"" && !isClosingQuote)
    let isDecimalOrTime = Self.decimalOrTimePuncts.contains(punct) && (effectiveBefore.last?.isNumber == true)

    let wantsTrailingSpace =
      settings.lumozyAutoSpace &&
      !isOpening &&
      !isDecimalOrTime &&
      (Self.autoSpaceAfterPuncts.contains(punct) || Self.closingWrappers.contains(punct) || isClosingQuote) &&
      after.first != " "

    let output = wantsTrailingSpace ? (punct + " ") : punct
    proxy.insertText(output)

    autoSpacePending = wantsTrailingSpace
    manualCapsOverride = false

    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.refreshAutoCap(userInputEmpty: self.controller?.rimeContext.isComposingEmpty ?? true)
    }
    return true
  }

  public func onBeforeReturnKey() {
    cancelFlashIfNeeded()
    autoSpacePending = false
    manualCapsOverride = false
    DispatchQueue.main.async { [weak self] in
      self?.refreshAutoCap(userInputEmpty: true)
    }
  }

  public func onBeforeBackspaceKey() {
    cancelFlashIfNeeded()
    autoSpacePending = false
    manualCapsOverride = false
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.refreshAutoCap(userInputEmpty: self.controller?.rimeContext.isComposingEmpty ?? true)
    }
  }

  // MARK: - Helpers

  private func cancelPendingFlashTimerOnly() {
    flashSpaceWorkItem?.cancel()
    flashSpaceWorkItem = nil
  }

  private static func isHandledPunctuation(_ s: String) -> Bool {
    eatSpaceBeforePuncts.contains(s) ||
      autoSpaceAfterPuncts.contains(s) ||
      openingWrappers.contains(s) ||
      closingWrappers.contains(s) ||
      s == "\""
  }

  private static func shouldAutoSpaceAfterWord(_ text: String) -> Bool {
    guard let last = text.last, !last.isWhitespace else { return false }
    let hasAsciiLetterOrApos = text.unicodeScalars.contains { scalar in
      (scalar.value >= 0x41 && scalar.value <= 0x5A) ||
        (scalar.value >= 0x61 && scalar.value <= 0x7A) ||
        scalar.value == 0x27
    }
    guard hasAsciiLetterOrApos else { return false }
    if let lastScalar = text.unicodeScalars.last {
      let isAsciiAlphaNumOrApos =
        (lastScalar.value >= 0x41 && lastScalar.value <= 0x5A) ||
        (lastScalar.value >= 0x61 && lastScalar.value <= 0x7A) ||
        (lastScalar.value >= 0x30 && lastScalar.value <= 0x39) ||
        lastScalar.value == 0x27
      return isAsciiAlphaNumOrApos
    }
    return false
  }

  private static func isSentenceStart(before: String) -> Bool {
    if before.isEmpty { return true }
    var idx = before.endIndex
    var sawWhitespace = false

    while idx > before.startIndex {
      let prevIdx = before.index(before: idx)
      let ch = before[prevIdx]
      if ch == "\n" || ch == "\r" {
        return true
      }
      if ch == " " || ch == "\t" {
        sawWhitespace = true
        idx = prevIdx
        continue
      }
      break
    }

    if idx == before.startIndex {
      return true
    }

    while idx > before.startIndex {
      let prevIdx = before.index(before: idx)
      let ch = before[prevIdx]
      if ignorableTrailingClosers.contains(ch) {
        idx = prevIdx
        continue
      }
      break
    }

    if idx == before.startIndex {
      return true
    }

    let anchorIdx = before.index(before: idx)
    let anchor = before[anchorIdx]
    guard sentenceEndPuncts.contains(anchor) else {
      return false
    }

    // 形如 3. 不在紧挨数字后误判为句首，除非后续有空格且前非缩写数字小数点未分隔
    if anchor == "." && !sawWhitespace {
      return false
    }
    return true
  }
}
