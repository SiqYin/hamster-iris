//
//  IrisWuControls.swift
//  小鸢吴语输入法Apple版自定义设置控件
//
//  1. IrisWuPillSegmentedToggle: 气泡状整体二选一开关，带平滑过渡动画与水平手势防误触。
//  2. IrisWuContinuousSegmentSlider: 无刻度线无极连续滑轨，后台等分 N 段，支持自由拖动与点击平滑过渡动画，
//     并区分垂直列表滑动与水平拖动手势，避免滚动设置页时误触中段选项。
//

import UIKit

enum IrisWuControlColors {
  static let pillTrack = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? UIColor(red: 0x16 / 255.0, green: 0x2B / 255.0, blue: 0x3D / 255.0, alpha: 1)
      : UIColor(red: 0xE8 / 255.0, green: 0xF1 / 255.0, blue: 0xF8 / 255.0, alpha: 1)
  }

  static let pillBorder = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? IrisWuPalette.accent.withAlphaComponent(0.45)
      : IrisWuPalette.accent.withAlphaComponent(0.25)
  }

  static let pillUnselectedText = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? UIColor(red: 0xB8 / 255.0, green: 0xD4 / 255.0, blue: 0xEC / 255.0, alpha: 1)
      : IrisWuPalette.deep
  }

  static let sliderTrack = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? IrisWuPalette.footnote.withAlphaComponent(0.45)
      : IrisWuPalette.footnote.withAlphaComponent(0.28)
  }

  static let sliderSelectedLabel = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? UIColor(red: 0x7F / 255.0, green: 0xB3 / 255.0, blue: 0xD5 / 255.0, alpha: 1)
      : IrisWuPalette.deep
  }

  static let sliderUnselectedLabel = UIColor { trait in
    trait.userInterfaceStyle == .dark
      ? UIColor(red: 0x8A / 255.0, green: 0xA6 / 255.0, blue: 0xBF / 255.0, alpha: 1)
      : IrisWuPalette.footnote
  }
}

// MARK: - 气泡状二选一控件

final class IrisWuPillSegmentedToggle: UIControl, UIGestureRecognizerDelegate {
  var onSelectionChanged: ((Int) -> Void)?

  private(set) var selectedIndex: Int = 0
  private var titles: [String] = ["", ""]

  private let trackView: UIView = {
    let v = UIView()
    v.backgroundColor = IrisWuControlColors.pillTrack
    v.layer.borderWidth = 1
    v.layer.borderColor = IrisWuControlColors.pillBorder.cgColor
    v.isUserInteractionEnabled = false
    return v
  }()

  private let bubbleView: UIView = {
    let v = UIView()
    v.backgroundColor = IrisWuPalette.accent
    v.layer.shadowColor = IrisWuPalette.deep.cgColor
    v.layer.shadowOpacity = 0.22
    v.layer.shadowRadius = 4
    v.layer.shadowOffset = CGSize(width: 0, height: 1.5)
    v.isUserInteractionEnabled = false
    return v
  }()

  private let leftLabel: UILabel = {
    let l = UILabel()
    l.textAlignment = .center
    l.font = .systemFont(ofSize: 15, weight: .medium)
    l.adjustsFontSizeToFitWidth = true
    l.minimumScaleFactor = 0.72
    l.lineBreakMode = .byTruncatingTail
    return l
  }()

  private let rightLabel: UILabel = {
    let l = UILabel()
    l.textAlignment = .center
    l.font = .systemFont(ofSize: 15, weight: .medium)
    l.adjustsFontSizeToFitWidth = true
    l.minimumScaleFactor = 0.72
    l.lineBreakMode = .byTruncatingTail
    return l
  }()

  private let selectionFeedback = UISelectionFeedbackGenerator()
  private var isDragging = false
  private var dragProgress: CGFloat = 0

  override init(frame: CGRect) {
    super.init(frame: frame)
    setup()
  }

  required init?(coder: NSCoder) {
    super.init(coder: coder)
    setup()
  }

  private func setup() {
    backgroundColor = .clear
    addSubview(trackView)
    addSubview(bubbleView)
    addSubview(leftLabel)
    addSubview(rightLabel)

    let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
    addGestureRecognizer(tap)

    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
    pan.delegate = self
    addGestureRecognizer(pan)
  }

  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: 46)
  }

  override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    trackView.layer.borderColor = IrisWuControlColors.pillBorder.cgColor
  }

  func configure(titles: [String], selectedIndex: Int) {
    if titles.count >= 2 {
      self.titles = [titles[0], titles[1]]
    }
    leftLabel.text = self.titles[0]
    rightLabel.text = self.titles[1]
    setSelectedIndex(selectedIndex, animated: false)
  }

  func setSelectedIndex(_ index: Int, animated: Bool) {
    let clamped = max(0, min(1, index))
    let changed = selectedIndex != clamped
    selectedIndex = clamped
    if !isDragging {
      dragProgress = CGFloat(clamped)
    }

    let applyFrames = {
      self.layoutBubble(progress: CGFloat(clamped))
      self.updateLabelStyles(activeIndex: clamped)
    }

    if animated && changed && bounds.width > 0 {
      UIView.animate(
        withDuration: 0.25,
        delay: 0,
        usingSpringWithDamping: 0.86,
        initialSpringVelocity: 0.35,
        options: [.curveEaseInOut, .allowUserInteraction, .beginFromCurrentState],
        animations: applyFrames
      )
    } else {
      applyFrames()
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    trackView.frame = bounds
    trackView.layer.cornerRadius = bounds.height / 2

    let halfWidth = bounds.width / 2
    let labelInset: CGFloat = 10
    leftLabel.frame = CGRect(x: labelInset, y: 0, width: max(0, halfWidth - labelInset * 2), height: bounds.height)
    rightLabel.frame = CGRect(x: halfWidth + labelInset, y: 0, width: max(0, halfWidth - labelInset * 2), height: bounds.height)

    layoutBubble(progress: isDragging ? dragProgress : CGFloat(selectedIndex))
    updateLabelStyles(activeIndex: isDragging ? (dragProgress >= 0.5 ? 1 : 0) : selectedIndex)
  }

  private func layoutBubble(progress: CGFloat) {
    guard bounds.width > 12, bounds.height > 8 else { return }
    let inset: CGFloat = 3.5
    let bubbleWidth = (bounds.width - inset * 2) / 2
    let bubbleHeight = bounds.height - inset * 2
    let clamped = max(0, min(1, progress))
    let x = inset + clamped * bubbleWidth
    bubbleView.frame = CGRect(x: x, y: inset, width: bubbleWidth, height: bubbleHeight)
    bubbleView.layer.cornerRadius = bubbleHeight / 2
  }

  private func updateLabelStyles(activeIndex: Int) {
    leftLabel.textColor = activeIndex == 0 ? .white : IrisWuControlColors.pillUnselectedText
    leftLabel.font = .systemFont(ofSize: 15, weight: activeIndex == 0 ? .semibold : .regular)
    rightLabel.textColor = activeIndex == 1 ? .white : IrisWuControlColors.pillUnselectedText
    rightLabel.font = .systemFont(ofSize: 15, weight: activeIndex == 1 ? .semibold : .regular)
  }

  @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
    guard bounds.width > 0 else { return }
    let x = recognizer.location(in: self).x
    let targetIndex = x < bounds.width / 2 ? 0 : 1
    commitUserSelection(targetIndex)
  }

  @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
    guard bounds.width > 12 else { return }
    let inset: CGFloat = 3.5
    let bubbleWidth = (bounds.width - inset * 2) / 2
    guard bubbleWidth > 0 else { return }

    switch recognizer.state {
    case .began:
      isDragging = true
      selectionFeedback.prepare()
      dragProgress = CGFloat(selectedIndex)
    case .changed:
      let x = recognizer.location(in: self).x
      let frac = max(0, min(1, (x - inset - bubbleWidth / 2) / bubbleWidth))
      dragProgress = frac
      layoutBubble(progress: frac)
      let previewIndex = frac >= 0.5 ? 1 : 0
      updateLabelStyles(activeIndex: previewIndex)
    case .ended, .cancelled, .failed:
      let velocityX = recognizer.velocity(in: self).x
      let targetIndex: Int
      if abs(velocityX) > 220 {
        targetIndex = velocityX > 0 ? 1 : 0
      } else {
        targetIndex = dragProgress >= 0.5 ? 1 : 0
      }
      isDragging = false
      commitUserSelection(targetIndex, forceAnimate: true)
    default:
      break
    }
  }

  private func commitUserSelection(_ targetIndex: Int, forceAnimate: Bool = false) {
    let changed = targetIndex != selectedIndex
    if changed {
      selectionFeedback.selectionChanged()
      setSelectedIndex(targetIndex, animated: true)
      onSelectionChanged?(targetIndex)
    } else if forceAnimate {
      UIView.animate(
        withDuration: 0.2,
        delay: 0,
        usingSpringWithDamping: 0.86,
        initialSpringVelocity: 0.3,
        options: [.curveEaseInOut, .allowUserInteraction],
        animations: {
          self.layoutBubble(progress: CGFloat(targetIndex))
          self.updateLabelStyles(activeIndex: targetIndex)
        }
      )
    }
  }

  override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
    if let pan = gestureRecognizer as? UIPanGestureRecognizer {
      let velocity = pan.velocity(in: self)
      return abs(velocity.x) >= abs(velocity.y)
    }
    return true
  }
}

// MARK: - 无刻度无极连续滑轨控件

final class IrisWuContinuousSegmentSlider: UIControl, UIGestureRecognizerDelegate {
  var onSelectionChanged: ((Int) -> Void)?

  private var labels: [String] = []
  private var labelViews: [UILabel] = []
  private var labelFontSize: CGFloat = 10
  private(set) var selectedIndex: Int = 0

  /// 连续滑块当前进度 [0, 1]（无视觉刻度线；后台均分为 N 段 [i/N, (i+1)/N)）
  private var currentFraction: CGFloat = 0.5
  private var isDragging = false
  private let horizontalPadding: CGFloat = 12
  private let trackHeight: CGFloat = 4
  private let thumbDiameter: CGFloat = 22

  private let trackBgView: UIView = {
    let v = UIView()
    v.backgroundColor = IrisWuControlColors.sliderTrack
    v.isUserInteractionEnabled = false
    return v
  }()

  private let trackFillView: UIView = {
    let v = UIView()
    v.backgroundColor = IrisWuPalette.accent
    v.isUserInteractionEnabled = false
    return v
  }()

  private let thumbView: UIView = {
    let v = UIView()
    v.backgroundColor = IrisWuPalette.accent
    v.layer.borderColor = UIColor.white.cgColor
    v.layer.borderWidth = 2
    v.layer.shadowColor = IrisWuPalette.deep.cgColor
    v.layer.shadowOpacity = 0.25
    v.layer.shadowRadius = 4
    v.layer.shadowOffset = CGSize(width: 0, height: 1.5)
    v.isUserInteractionEnabled = false
    return v
  }()

  private let selectionFeedback = UISelectionFeedbackGenerator()

  override init(frame: CGRect) {
    super.init(frame: frame)
    setup()
  }

  required init?(coder: NSCoder) {
    super.init(coder: coder)
    setup()
  }

  private func setup() {
    backgroundColor = .clear
    addSubview(trackBgView)
    addSubview(trackFillView)
    addSubview(thumbView)

    let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
    addGestureRecognizer(tap)

    let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
    pan.delegate = self
    addGestureRecognizer(pan)
  }

  override var intrinsicContentSize: CGSize {
    CGSize(width: UIView.noIntrinsicMetric, height: 68)
  }

  func configure(labels: [String], selectedIndex: Int, labelFontSize: CGFloat) {
    self.labelFontSize = labelFontSize
    let countChanged = self.labels != labels
    self.labels = labels

    if countChanged {
      labelViews.forEach { $0.removeFromSuperview() }
      labelViews = labels.map { text in
        let l = UILabel()
        l.text = text
        l.textAlignment = .center
        l.numberOfLines = 2
        l.adjustsFontSizeToFitWidth = true
        l.minimumScaleFactor = 0.65
        l.lineBreakMode = .byWordWrapping
        l.isUserInteractionEnabled = false
        addSubview(l)
        return l
      }
      invalidateIntrinsicContentSize()
    }

    setSelectedIndex(selectedIndex, animated: false)
    setNeedsLayout()
  }

  func setSelectedIndex(_ index: Int, animated: Bool) {
    guard !labels.isEmpty else { return }
    let clamped = max(0, min(labels.count - 1, index))
    let changed = selectedIndex != clamped
    selectedIndex = clamped
    let targetFraction = Self.centerFraction(for: clamped, count: labels.count)
    currentFraction = targetFraction

    let apply = {
      self.layoutTrackAndThumb(fraction: targetFraction)
      self.updateLabelStyles()
    }

    if animated && changed && bounds.width > 0 {
      UIView.animate(
        withDuration: 0.25,
        delay: 0,
        usingSpringWithDamping: 0.86,
        initialSpringVelocity: 0.35,
        options: [.curveEaseInOut, .allowUserInteraction, .beginFromCurrentState],
        animations: apply
      )
    } else {
      apply()
    }
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard bounds.width > horizontalPadding * 2, !labels.isEmpty else { return }
    let count = labels.count
    let usableWidth = bounds.width - horizontalPadding * 2
    let segWidth = usableWidth / CGFloat(count)
    let trackY: CGFloat = 18

    trackBgView.frame = CGRect(x: horizontalPadding, y: trackY - trackHeight / 2, width: usableWidth, height: trackHeight)
    trackBgView.layer.cornerRadius = trackHeight / 2

    let frac = isDragging ? currentFraction : Self.centerFraction(for: selectedIndex, count: count)
    layoutTrackAndThumb(fraction: frac)

    let labelTop = trackY + thumbDiameter / 2 + 6
    let labelHeight = max(24, bounds.height - labelTop)
    for (idx, lbl) in labelViews.enumerated() {
      let x = horizontalPadding + CGFloat(idx) * segWidth
      lbl.frame = CGRect(x: x + 1, y: labelTop, width: max(0, segWidth - 2), height: labelHeight)
    }
    updateLabelStyles()
  }

  private func layoutTrackAndThumb(fraction: CGFloat) {
    guard bounds.width > horizontalPadding * 2 else { return }
    let usableWidth = bounds.width - horizontalPadding * 2
    let clamped = max(0, min(1, fraction))
    let trackY: CGFloat = 18
    let thumbCenterX = horizontalPadding + clamped * usableWidth

    trackFillView.frame = CGRect(
      x: horizontalPadding,
      y: trackY - trackHeight / 2,
      width: max(0, thumbCenterX - horizontalPadding),
      height: trackHeight
    )
    trackFillView.layer.cornerRadius = trackHeight / 2

    thumbView.frame = CGRect(
      x: thumbCenterX - thumbDiameter / 2,
      y: trackY - thumbDiameter / 2,
      width: thumbDiameter,
      height: thumbDiameter
    )
    thumbView.layer.cornerRadius = thumbDiameter / 2
  }

  private func updateLabelStyles() {
    for (idx, lbl) in labelViews.enumerated() {
      let isSelected = idx == selectedIndex
      lbl.font = .systemFont(ofSize: labelFontSize, weight: isSelected ? .semibold : .regular)
      lbl.textColor = isSelected ? IrisWuControlColors.sliderSelectedLabel : IrisWuControlColors.sliderUnselectedLabel
    }
  }

  @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
    guard !labels.isEmpty else { return }
    let frac = fraction(forX: recognizer.location(in: self).x)
    let idx = Self.segmentIndex(for: frac, count: labels.count)
    let changed = idx != selectedIndex
    if changed {
      selectionFeedback.selectionChanged()
    }
    setSelectedIndex(idx, animated: true)
    if changed {
      onSelectionChanged?(idx)
    }
  }

  @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
    guard !labels.isEmpty else { return }
    let x = recognizer.location(in: self).x
    let frac = fraction(forX: x)
    let idx = Self.segmentIndex(for: frac, count: labels.count)

    switch recognizer.state {
    case .began:
      isDragging = true
      selectionFeedback.prepare()
      currentFraction = frac
      layoutTrackAndThumb(fraction: frac)
      if idx != selectedIndex {
        selectedIndex = idx
        updateLabelStyles()
        selectionFeedback.selectionChanged()
        onSelectionChanged?(idx)
      }
    case .changed:
      currentFraction = frac
      layoutTrackAndThumb(fraction: frac)
      if idx != selectedIndex {
        selectedIndex = idx
        updateLabelStyles()
        selectionFeedback.selectionChanged()
        onSelectionChanged?(idx)
      }
    case .ended, .cancelled, .failed:
      isDragging = false
      let changed = idx != selectedIndex
      selectedIndex = idx
      let snapFrac = Self.centerFraction(for: idx, count: labels.count)
      currentFraction = snapFrac
      UIView.animate(
        withDuration: 0.22,
        delay: 0,
        usingSpringWithDamping: 0.86,
        initialSpringVelocity: 0.3,
        options: [.curveEaseInOut, .allowUserInteraction],
        animations: {
          self.layoutTrackAndThumb(fraction: snapFrac)
          self.updateLabelStyles()
        }
      )
      if changed {
        onSelectionChanged?(idx)
      }
    default:
      break
    }
  }

  private func fraction(forX x: CGFloat) -> CGFloat {
    let usableWidth = max(1, bounds.width - horizontalPadding * 2)
    return max(0, min(1, (x - horizontalPadding) / usableWidth))
  }

  private static func segmentIndex(for fraction: CGFloat, count: Int) -> Int {
    guard count > 0 else { return 0 }
    let clamped = max(0, min(0.999999, fraction))
    return max(0, min(count - 1, Int(floor(clamped * CGFloat(count)))))
  }

  private static func centerFraction(for index: Int, count: Int) -> CGFloat {
    guard count > 0 else { return 0.5 }
    return (CGFloat(index) + 0.5) / CGFloat(count)
  }

  override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
    if let pan = gestureRecognizer as? UIPanGestureRecognizer {
      let velocity = pan.velocity(in: self)
      return abs(velocity.x) >= abs(velocity.y)
    }
    return true
  }
}
