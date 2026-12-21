//
//  IrisWuSettingsRootView.swift
//  小鸢吴语输入法Apple版设置页（App 内）
//
//  控件对应关系：
//  1. 界面语言随系统（简体中文/繁體中文/English/日本語），见 IrisWuL10n
//  2. 气泡二选一「默认输入方案」：左 吴语混合腔 / 右 吴语拼音文，默认 吴语混合腔
//  3. 气泡二选一「拼音文默认汉字注释」：左 有汉字注释 / 右 无汉字注释，默认 有汉字注释
//  4. 开关「独立小撇键（'）」：默认开启
//  5. 拼音文智能辅助 4 个独立开关：句首自动大写、词间自动空格、误按空格自动纠错、标点前回吃空格，默认全开
//  6. 无极分段滑轨「默认汉字标准」：Rime繁体 吴语汉字 香港繁体 台湾正体 日本新字体 大陆简体 雪萤汉字，默认 吴语汉字
//  7. 兼容吴语协会拼音 + 变体合并开关 11 个，默认全开
//  8. 无极分段滑轨「u韵变体」：依苏州 依评弹音 依苏沪混合腔 依上海 兼容，默认 兼容
//  9. 行「注拼音字数」输入框默认 1（0-10，输入即实时生效）
// 10. 小按钮「恢复出厂设定」，点击弹窗确认后恢复全部出厂默认值并实时重新部署
// 11. 移除手动「应用并重新部署」按钮：任何修改自动实时保存并在后台防抖部署生效
//

import HamsterKit
import HamsterUIKit
import UIKit

/// 站点 https://siqyin.github.io/wugniu_zyinzozin/ 的蓝色系配色
enum IrisWuPalette {
  static let deep = UIColor(red: 0x1A / 255.0, green: 0x52 / 255.0, blue: 0x76 / 255.0, alpha: 1)
  static let accent = UIColor(red: 0x29 / 255.0, green: 0x80 / 255.0, blue: 0xB9 / 255.0, alpha: 1)
  static let footnote = UIColor(red: 0x5B / 255.0, green: 0x7F / 255.0, blue: 0x9E / 255.0, alpha: 1)
}

// MARK: - 行与分区标识

enum IrisWuControlId {
  case defaultSchemaPill
  case lumozyCommentPill
  case chineseStandardSlider
  case uRhymeSlider
  case dedicatedApostrophe
  case keyboardLayoutPill
  case lumozyAutoCap
  case lumozyAutoSpace
  case lumozySmartSpaceFix
  case lumozyPunctEatSpace
  case associationPinyin
  case jianTuan
  case ganGuan
  case qiuQuan
  case daDang
  case zouJiu
  case liLyu
  case maMo
  case guoGuo
  case waMai
  case siShu
  case uenAbbrev
  case spellingHintsField
  case resetFactoryButton
}

struct IrisWuRow {
  enum Kind {
    case pillToggle(id: IrisWuControlId, titles: [String], index: Int)
    case continuousSlider(id: IrisWuControlId, labels: [String], index: Int, labelFontSize: CGFloat)
    case toggle(id: IrisWuControlId, title: String, detail: String?, isOn: Bool)
    case numberField(id: IrisWuControlId, value: Int, placeholder: String)
    case reset(id: IrisWuControlId, title: String)
  }

  let kind: Kind

  var controlId: IrisWuControlId {
    switch kind {
    case let .pillToggle(id, _, _): return id
    case let .continuousSlider(id, _, _, _): return id
    case let .toggle(id, _, _, _): return id
    case let .numberField(id, _, _): return id
    case let .reset(id, _): return id
    }
  }
}

struct IrisWuSectionModel {
  let header: String?
  let footer: String?
  let rows: [IrisWuRow]
}

// MARK: - 气泡二选一单元格

class IrisWuPillToggleCell: NibLessTableViewCell {
  static let identifier = "IrisWuPillToggleCell"

  private let pill = IrisWuPillSegmentedToggle(frame: .zero)
  private var onChange: ((Int) -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear

    pill.translatesAutoresizingMaskIntoConstraints = false
    pill.onSelectionChanged = { [weak self] idx in
      self?.onChange?(idx)
    }

    contentView.addSubview(pill)
    NSLayoutConstraint.activate([
      pill.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
      pill.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
      pill.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      pill.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
      pill.heightAnchor.constraint(equalToConstant: 46),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(titles: [String], index: Int, onChange: ((Int) -> Void)?) {
    self.onChange = nil
    pill.configure(titles: titles, selectedIndex: index)
    self.onChange = onChange
  }

  func setSelectedIndex(_ index: Int, animated: Bool) {
    pill.setSelectedIndex(index, animated: animated)
  }
}

// MARK: - 无极连续滑轨单元格

class IrisWuContinuousSliderCell: NibLessTableViewCell {
  static let identifier = "IrisWuContinuousSliderCell"

  private let slider = IrisWuContinuousSegmentSlider(frame: .zero)
  private var onChange: ((Int) -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear

    slider.translatesAutoresizingMaskIntoConstraints = false
    slider.onSelectionChanged = { [weak self] idx in
      self?.onChange?(idx)
    }

    contentView.addSubview(slider)
    NSLayoutConstraint.activate([
      slider.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
      slider.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
      slider.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      slider.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
      slider.heightAnchor.constraint(greaterThanOrEqualToConstant: 66),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(labels: [String], index: Int, labelFontSize: CGFloat, onChange: ((Int) -> Void)?) {
    self.onChange = nil
    slider.configure(labels: labels, selectedIndex: index, labelFontSize: labelFontSize)
    self.onChange = onChange
  }

  func setSelectedIndex(_ index: Int, animated: Bool) {
    slider.setSelectedIndex(index, animated: animated)
  }
}

// MARK: - 开关单元格

class IrisWuToggleCell: NibLessTableViewCell {
  static let identifier = "IrisWuToggleCell"

  private let titleLabel: UILabel = {
    let l = UILabel()
    l.font = .systemFont(ofSize: 16)
    l.numberOfLines = 0
    return l
  }()

  private let detailLabel: UILabel = {
    let l = UILabel()
    l.font = .systemFont(ofSize: 12)
    l.textColor = IrisWuPalette.footnote
    l.numberOfLines = 0
    return l
  }()

  private let toggle = UISwitch()
  private var onChange: ((Bool) -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    toggle.onTintColor = IrisWuPalette.accent
    toggle.translatesAutoresizingMaskIntoConstraints = false
    toggle.addTarget(self, action: #selector(toggleChanged), for: .valueChanged)

    let textStack = UIStackView(arrangedSubviews: [titleLabel, detailLabel])
    textStack.axis = .vertical
    textStack.spacing = 3
    textStack.translatesAutoresizingMaskIntoConstraints = false

    contentView.addSubview(textStack)
    contentView.addSubview(toggle)
    NSLayoutConstraint.activate([
      textStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
      textStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
      textStack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      textStack.trailingAnchor.constraint(equalTo: toggle.leadingAnchor, constant: -10),
      toggle.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
      toggle.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(title: String, detail: String?, isOn: Bool, onChange: ((Bool) -> Void)?) {
    self.onChange = nil
    titleLabel.text = title
    detailLabel.text = detail
    detailLabel.isHidden = (detail ?? "").isEmpty
    toggle.isOn = isOn
    self.onChange = onChange
  }

  func setIsOn(_ isOn: Bool, animated: Bool) {
    toggle.setOn(isOn, animated: animated)
  }

  @objc private func toggleChanged() {
    onChange?(toggle.isOn)
  }
}

// MARK: - 数字输入单元格（输入即实时生效）

class IrisWuNumberFieldCell: NibLessTableViewCell, UITextFieldDelegate {
  static let identifier = "IrisWuNumberFieldCell"

  private let field: UITextField = {
    let f = UITextField()
    f.keyboardType = .numberPad
    f.textAlignment = .right
    f.font = .systemFont(ofSize: 16)
    return f
  }()

  private var onChange: ((Int) -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    field.delegate = self
    field.translatesAutoresizingMaskIntoConstraints = false
    field.addTarget(self, action: #selector(fieldEditingChanged), for: .editingChanged)
    field.addTarget(self, action: #selector(fieldEditingDidEnd), for: .editingDidEnd)

    let toolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
    let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let done = UIBarButtonItem(title: IrisWuL10n.fieldDone, style: .done, target: self, action: #selector(doneTapped))
    toolbar.items = [flex, done]
    toolbar.sizeToFit()
    field.inputAccessoryView = toolbar

    contentView.addSubview(field)
    NSLayoutConstraint.activate([
      field.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
      field.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
      field.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      field.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(value: Int, placeholder: String, forceText: Bool = false, onChange: ((Int) -> Void)?) {
    self.onChange = nil
    if forceText || !field.isFirstResponder {
      field.text = String(value)
    }
    field.placeholder = placeholder
    self.onChange = onChange
  }

  @objc private func doneTapped() {
    field.endEditing(true)
  }

  @objc private func fieldEditingChanged() {
    let raw = field.text ?? ""
    guard !raw.isEmpty, let value = Int(raw) else { return }
    let clamped = max(0, min(10, value))
    if value != clamped {
      field.text = String(clamped)
    }
    onChange?(clamped)
  }

  @objc private func fieldEditingDidEnd() {
    let value = Int(field.text ?? "") ?? 1
    let clamped = max(0, min(10, value))
    field.text = String(clamped)
    onChange?(clamped)
  }

  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
    textField.endEditing(true)
    return true
  }
}

// MARK: - 恢复出厂设定小按钮单元格

class IrisWuResetCell: NibLessTableViewCell {
  static let identifier = "IrisWuResetCell"

  private let button = UIButton(type: .system)
  private var onReset: (() -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear

    button.backgroundColor = IrisWuControlColors.pillTrack.withAlphaComponent(0.6)
    button.setTitleColor(IrisWuControlColors.sliderSelectedLabel, for: .normal)
    button.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
    button.layer.cornerRadius = 10
    button.layer.borderWidth = 1
    button.layer.borderColor = IrisWuControlColors.pillBorder.cgColor
    button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 20, bottom: 8, right: 20)
    button.translatesAutoresizingMaskIntoConstraints = false
    button.addTarget(self, action: #selector(resetTapped), for: .touchUpInside)

    contentView.addSubview(button)
    NSLayoutConstraint.activate([
      button.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
      button.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
      button.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      button.heightAnchor.constraint(equalToConstant: 38),
      button.widthAnchor.constraint(greaterThanOrEqualToConstant: 180),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    button.layer.borderColor = IrisWuControlColors.pillBorder.cgColor
  }

  func update(title: String, onReset: (() -> Void)?) {
    button.setTitle(title, for: .normal)
    self.onReset = onReset
  }

  @objc private func resetTapped() {
    onReset?()
  }
}

// MARK: - 页面主体

class IrisWuSettingsRootView: NibLessView {
  var onSettingsChanged: ((IrisWuSettings) -> Void)?
  var onResetFactory: (() -> Void)?

  private var settings: IrisWuSettings {
    didSet {
      if oldValue != settings {
        onSettingsChanged?(settings)
      }
    }
  }

  private lazy var sections: [IrisWuSectionModel] = Self.buildSections(settings: settings)

  private lazy var tableView: UITableView = {
    let t = UITableView(frame: .zero, style: .insetGrouped)
    t.register(IrisWuPillToggleCell.self, forCellReuseIdentifier: IrisWuPillToggleCell.identifier)
    t.register(IrisWuContinuousSliderCell.self, forCellReuseIdentifier: IrisWuContinuousSliderCell.identifier)
    t.register(IrisWuToggleCell.self, forCellReuseIdentifier: IrisWuToggleCell.identifier)
    t.register(IrisWuNumberFieldCell.self, forCellReuseIdentifier: IrisWuNumberFieldCell.identifier)
    t.register(IrisWuResetCell.self, forCellReuseIdentifier: IrisWuResetCell.identifier)
    t.dataSource = self
    t.delegate = self
    t.keyboardDismissMode = .onDrag
    t.sectionFooterHeight = UITableView.automaticDimension
    t.estimatedSectionFooterHeight = 44
    t.backgroundColor = .systemGroupedBackground
    t.translatesAutoresizingMaskIntoConstraints = false
    return t
  }()

  init(frame: CGRect = .zero, settings: IrisWuSettings) {
    self.settings = settings
    super.init(frame: frame)
    constructViewHierarchy()
    activateViewConstraints()
  }

  override public func constructViewHierarchy() {
    addSubview(tableView)
  }

  override public func activateViewConstraints() {
    tableView.fillSuperview()
  }

  /// 外部重置（如恢复出厂设定）时同步更新数据与全部可见控件状态（支持平滑过渡动画）
  func applySettings(_ newSettings: IrisWuSettings, animated: Bool) {
    endEditing(true)
    settings = newSettings
    sections = Self.buildSections(settings: newSettings)

    for cell in tableView.visibleCells {
      guard let indexPath = tableView.indexPath(for: cell),
            indexPath.section < sections.count,
            indexPath.row < sections[indexPath.section].rows.count
      else { continue }
      let row = sections[indexPath.section].rows[indexPath.row]
      switch row.kind {
      case let .pillToggle(_, _, index):
        (cell as? IrisWuPillToggleCell)?.setSelectedIndex(index, animated: animated)
      case let .continuousSlider(_, _, index, _):
        (cell as? IrisWuContinuousSliderCell)?.setSelectedIndex(index, animated: animated)
      case let .toggle(_, _, _, isOn):
        (cell as? IrisWuToggleCell)?.setIsOn(isOn, animated: animated)
      case let .numberField(_, value, placeholder):
        (cell as? IrisWuNumberFieldCell)?.update(value: value, placeholder: placeholder, forceText: true) { [weak self] newValue in
          self?.settings.spellingHints = newValue
        }
      case .reset:
        break
      }
    }
  }

  private static func buildSections(settings: IrisWuSettings) -> [IrisWuSectionModel] {
    return [
      // 1. 默认输入方案（气泡状二选一：吴语混合腔 / 吴语拼音文）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionSchema,
        footer: IrisWuL10n.footerSchema,
        rows: [
          IrisWuRow(kind: .pillToggle(
            id: .defaultSchemaPill,
            titles: [IrisWuL10n.schemaSuwu, IrisWuL10n.schemaLumozy],
            index: settings.defaultSchemaIndex
          )),
        ]
      ),
      // 2. 拼音文默认汉字注释（气泡状二选一：有汉字注释 / 无汉字注释，出厂默认有）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionLumozyComment,
        footer: IrisWuL10n.footerLumozyComment,
        rows: [
          IrisWuRow(kind: .pillToggle(
            id: .lumozyCommentPill,
            titles: [IrisWuL10n.lumozyCommentOn, IrisWuL10n.lumozyCommentOff],
            index: settings.lumozyDefaultComment ? 0 : 1
          )),
        ]
      ),
      // 3. 键盘布局（独立小撇键开关 + 键盘配列气泡二选一）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionKeyboardLayout,
        footer: IrisWuL10n.footerKeyboardLayout,
        rows: [
          IrisWuRow(kind: .toggle(
            id: .dedicatedApostrophe,
            title: IrisWuL10n.tDedicatedApostrophe,
            detail: IrisWuL10n.dDedicatedApostrophe,
            isOn: settings.dedicatedApostropheKey
          )),
          IrisWuRow(kind: .pillToggle(
            id: .keyboardLayoutPill,
            titles: [IrisWuL10n.keyboardLayoutRecommended, IrisWuL10n.keyboardLayoutDefault],
            index: settings.keyboardLayoutIndex
          )),
        ]
      ),
      // 4. 拼音文智能辅助（4 个独立开关，默认全开）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionLumozyAssist,
        footer: IrisWuL10n.footerLumozyAssist,
        rows: [
          IrisWuRow(kind: .toggle(id: .lumozyAutoCap, title: IrisWuL10n.tLumozyAutoCap, detail: IrisWuL10n.dLumozyAutoCap, isOn: settings.lumozyAutoCap)),
          IrisWuRow(kind: .toggle(id: .lumozyAutoSpace, title: IrisWuL10n.tLumozyAutoSpace, detail: IrisWuL10n.dLumozyAutoSpace, isOn: settings.lumozyAutoSpace)),
          IrisWuRow(kind: .toggle(id: .lumozySmartSpaceFix, title: IrisWuL10n.tLumozySmartSpaceFix, detail: IrisWuL10n.dLumozySmartSpaceFix, isOn: settings.lumozySmartSpaceFix)),
          IrisWuRow(kind: .toggle(id: .lumozyPunctEatSpace, title: IrisWuL10n.tLumozyPunctEatSpace, detail: IrisWuL10n.dLumozyPunctEatSpace, isOn: settings.lumozyPunctEatSpace)),
        ]
      ),
      // 5. 默认汉字标准（无刻度连续分段滑轨，默认 index 1 吴语汉字）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionStandard,
        footer: IrisWuL10n.captionWyHanzi,
        rows: [
          IrisWuRow(kind: .continuousSlider(
            id: .chineseStandardSlider,
            labels: IrisWuL10n.charsetOptions,
            index: settings.chineseStandardIndex,
            labelFontSize: 10
          )),
        ]
      ),
      // 6. 拼音变体（12 个开关，默认全开）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionVariants,
        footer: IrisWuL10n.footerVariants,
        rows: [
          IrisWuRow(kind: .toggle(id: .associationPinyin, title: IrisWuL10n.tAssociation, detail: IrisWuL10n.dAssociation, isOn: settings.associationPinyin)),
          IrisWuRow(kind: .toggle(id: .jianTuan, title: IrisWuL10n.tJianTuan, detail: IrisWuL10n.dJianTuan, isOn: settings.jianTuan)),
          IrisWuRow(kind: .toggle(id: .ganGuan, title: IrisWuL10n.tGanGuan, detail: IrisWuL10n.dGanGuan, isOn: settings.ganGuan)),
          IrisWuRow(kind: .toggle(id: .qiuQuan, title: IrisWuL10n.tQiuQuan, detail: IrisWuL10n.dQiuQuan, isOn: settings.qiuQuan)),
          IrisWuRow(kind: .toggle(id: .daDang, title: IrisWuL10n.tDaDang, detail: IrisWuL10n.dDaDang, isOn: settings.daDang)),
          IrisWuRow(kind: .toggle(id: .zouJiu, title: IrisWuL10n.tZouJiu, detail: IrisWuL10n.dZouJiu, isOn: settings.zouJiu)),
          IrisWuRow(kind: .toggle(id: .liLyu, title: IrisWuL10n.tLiLyu, detail: IrisWuL10n.dLiLyu, isOn: settings.liLyu)),
          IrisWuRow(kind: .toggle(id: .maMo, title: IrisWuL10n.tMaMo, detail: IrisWuL10n.dMaMo, isOn: settings.maMo)),
          IrisWuRow(kind: .toggle(id: .guoGuo, title: IrisWuL10n.tGuoGuo, detail: IrisWuL10n.dGuoGuo, isOn: settings.guoGuo)),
          IrisWuRow(kind: .toggle(id: .waMai, title: IrisWuL10n.tWaMai, detail: IrisWuL10n.dWaMai, isOn: settings.waMai)),
          IrisWuRow(kind: .toggle(id: .siShu, title: IrisWuL10n.tSiShu, detail: IrisWuL10n.dSiShu, isOn: settings.siShu)),
          IrisWuRow(kind: .toggle(id: .uenAbbrev, title: IrisWuL10n.tUenAbbrev, detail: IrisWuL10n.dUenAbbrev, isOn: settings.uenAbbrev)),
        ]
      ),
      // 7. u韵变体（无刻度连续分段滑轨，默认 index 4 兼容）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionURhyme,
        footer: IrisWuL10n.footerURhyme,
        rows: [
          IrisWuRow(kind: .continuousSlider(
            id: .uRhymeSlider,
            labels: IrisWuL10n.uRhymeOptions,
            index: settings.uRhymeVariantIndex,
            labelFontSize: 11
          )),
        ]
      ),
      // 8. 注拼音字数（默认 1，输入即实时更新）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionHints,
        footer: IrisWuL10n.captionHints,
        rows: [
          IrisWuRow(kind: .numberField(
            id: .spellingHintsField,
            value: settings.spellingHints,
            placeholder: IrisWuL10n.hintsPlaceholder
          )),
        ]
      ),
      // 9. 恢复出厂设定 + 实时生效说明
      IrisWuSectionModel(
        header: nil,
        footer: IrisWuL10n.footerApply,
        rows: [
          IrisWuRow(kind: .reset(id: .resetFactoryButton, title: IrisWuL10n.resetFactoryButton)),
        ]
      ),
    ]
  }
}

// MARK: - UITableViewDataSource

extension IrisWuSettingsRootView: UITableViewDataSource {
  public func numberOfSections(in tableView: UITableView) -> Int {
    return sections.count
  }

  public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return sections[section].rows.count
  }

  public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let row = sections[indexPath.section].rows[indexPath.row]

    switch row.kind {
    case let .pillToggle(id, titles, index):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuPillToggleCell.identifier, for: indexPath)
      guard let pillCell = cell as? IrisWuPillToggleCell else { return cell }
      pillCell.update(titles: titles, index: index) { [weak self] newIndex in
        self?.handleSelectionChange(id: id, index: newIndex)
      }
      return pillCell

    case let .continuousSlider(id, labels, index, labelFontSize):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuContinuousSliderCell.identifier, for: indexPath)
      guard let sliderCell = cell as? IrisWuContinuousSliderCell else { return cell }
      sliderCell.update(labels: labels, index: index, labelFontSize: labelFontSize) { [weak self] newIndex in
        self?.handleSelectionChange(id: id, index: newIndex)
      }
      return sliderCell

    case let .toggle(id, title, detail, isOn):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuToggleCell.identifier, for: indexPath)
      guard let toggleCell = cell as? IrisWuToggleCell else { return cell }
      toggleCell.update(title: title, detail: detail, isOn: isOn) { [weak self] newValue in
        self?.handleToggleChange(id: id, value: newValue)
      }
      return toggleCell

    case let .numberField(_, value, placeholder):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuNumberFieldCell.identifier, for: indexPath)
      guard let fieldCell = cell as? IrisWuNumberFieldCell else { return cell }
      fieldCell.update(value: value, placeholder: placeholder) { [weak self] newValue in
        self?.settings.spellingHints = newValue
      }
      return fieldCell

    case let .reset(_, title):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuResetCell.identifier, for: indexPath)
      guard let resetCell = cell as? IrisWuResetCell else { return cell }
      resetCell.update(title: title) { [weak self] in
        self?.onResetFactory?()
      }
      return resetCell
    }
  }
}

// MARK: - UITableViewDelegate

extension IrisWuSettingsRootView: UITableViewDelegate {
  public func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    return sections[section].header
  }

  public func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
    guard let footer = sections[section].footer, !footer.isEmpty else { return nil }
    let label = UILabel()
    label.text = footer
    label.font = .systemFont(ofSize: 12)
    label.textColor = IrisWuPalette.footnote
    label.numberOfLines = 0
    let container = UIView()
    container.backgroundColor = .clear
    label.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(label)
    NSLayoutConstraint.activate([
      label.topAnchor.constraint(equalTo: container.topAnchor, constant: 2),
      label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6),
      label.leadingAnchor.constraint(equalTo: container.layoutMarginsGuide.leadingAnchor, constant: 8),
      label.trailingAnchor.constraint(equalTo: container.layoutMarginsGuide.trailingAnchor, constant: -8),
    ])
    return container
  }
}

// MARK: - 变更分发

extension IrisWuSettingsRootView {
  private func handleSelectionChange(id: IrisWuControlId, index: Int) {
    switch id {
    case .defaultSchemaPill:
      settings.defaultSchemaIndex = index
    case .lumozyCommentPill:
      settings.lumozyDefaultComment = (index == 0)
    case .keyboardLayoutPill:
      settings.keyboardLayoutIndex = index
    case .chineseStandardSlider:
      settings.chineseStandardIndex = index
    case .uRhymeSlider:
      settings.uRhymeVariantIndex = index
    default:
      break
    }
    sections = Self.buildSections(settings: settings)
  }

  private func handleToggleChange(id: IrisWuControlId, value: Bool) {
    switch id {
    case .dedicatedApostrophe: settings.dedicatedApostropheKey = value
    case .lumozyAutoCap: settings.lumozyAutoCap = value
    case .lumozyAutoSpace: settings.lumozyAutoSpace = value
    case .lumozySmartSpaceFix: settings.lumozySmartSpaceFix = value
    case .lumozyPunctEatSpace: settings.lumozyPunctEatSpace = value
    case .associationPinyin: settings.associationPinyin = value
    case .jianTuan: settings.jianTuan = value
    case .ganGuan: settings.ganGuan = value
    case .qiuQuan: settings.qiuQuan = value
    case .daDang: settings.daDang = value
    case .zouJiu: settings.zouJiu = value
    case .liLyu: settings.liLyu = value
    case .maMo: settings.maMo = value
    case .guoGuo: settings.guoGuo = value
    case .waMai: settings.waMai = value
    case .siShu: settings.siShu = value
    case .uenAbbrev: settings.uenAbbrev = value
    default: break
    }
    sections = Self.buildSections(settings: settings)
  }
}
