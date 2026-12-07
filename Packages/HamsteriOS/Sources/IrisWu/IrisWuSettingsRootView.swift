//
//  IrisWuSettingsRootView.swift
//  小鸢吴语输入法Apple版设置页（App 内）
//
//  控件对应关系（与需求逐条对照）：
//  1. 界面语言随系统（简体中文/繁體中文/English/日本語），见 IrisWuL10n
//  2. 滑块「默认输入方案」：左 吴语混合腔 / 右 吴语拼音文，默认 吴语混合腔
//  3. 滑块「默认汉字标准」：Rime繁体 吴语汉字 香港繁体 台湾正体 日本新字体 大陆简体 雪萤汉字，默认 吴语汉字，下方小字介绍
//  4. 按钮「兼容吴语协会拼音」默认打开
//  5. 变体合并开关 11 个，默认全部打开
//  6. 滑块「u韵变体」：依苏州 依评弹音 依苏沪混合腔 依上海 兼容，默认 兼容
//  7. 行「注拼音字数」输入框默认 1，下方备注 0-10、0 即不备注
//  8. 容差 au=>ao、ao=>oa 不提供开关（永不启用）；oe=>eo 由方案定制生成器默认启用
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

// MARK: - 行模型

struct IrisWuRow {
  enum Kind {
    case slider(labels: [String], index: Int, labelFontSize: CGFloat)
    case toggle(title: String, detail: String?, isOn: Bool)
    case numberField(value: Int, placeholder: String)
    case apply(title: String)
  }

  let kind: Kind
}

struct IrisWuSectionModel {
  let header: String?
  let footer: String?
  let rows: [IrisWuRow]
}

// MARK: - 滑块行（StepSlider）

class IrisWuSliderCell: NibLessTableViewCell {
  static let identifier = "IrisWuSliderCell"

  private let slider = StepSlider(frame: .zero)
  private var onChange: ((Int) -> Void)? = nil

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear

    slider.enableHapticFeedback = true
    slider.trackHeight = 4
    slider.trackCircleRadius = 5
    slider.sliderCircleRadius = 11
    slider.trackColor = IrisWuPalette.footnote.withAlphaComponent(0.35)
    slider.sliderCircleColor = IrisWuPalette.accent
    slider.tintColor = IrisWuPalette.accent
    slider.labelColor = IrisWuPalette.footnote
    slider.labelFont = .systemFont(ofSize: 11)
    slider.labelOffset = 12
    slider.adjustLabel = true
    slider.translatesAutoresizingMaskIntoConstraints = false
    slider.addTarget(self, action: #selector(sliderValueChanged), for: .valueChanged)

    contentView.addSubview(slider)
    NSLayoutConstraint.activate([
      slider.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
      slider.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      slider.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
      slider.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(labels: [String], index: Int, labelFontSize: CGFloat, onChange: ((Int) -> Void)?) {
    self.onChange = nil
    slider.labelFont = .systemFont(ofSize: labelFontSize)
    slider.setLabels(labels)
    slider.setIndex(UInt(index))
    self.onChange = onChange
  }

  @objc private func sliderValueChanged() {
    onChange?(Int(slider.index))
  }
}

// MARK: - 开关行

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

  private var onChange: ((Bool) -> Void)? = nil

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

  @objc private func toggleChanged() {
    onChange?(toggle.isOn)
  }
}

// MARK: - 数字输入行

class IrisWuNumberFieldCell: NibLessTableViewCell, UITextFieldDelegate {
  static let identifier = "IrisWuNumberFieldCell"

  private let field: UITextField = {
    let f = UITextField()
    f.keyboardType = .numberPad
    f.textAlignment = .right
    f.font = .systemFont(ofSize: 16)
    return f
  }()

  private var onChange: ((Int) -> Void)? = nil

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    field.delegate = self
    field.translatesAutoresizingMaskIntoConstraints = false
    field.addTarget(self, action: #selector(fieldEditingDidEnd), for: .editingDidEnd)

    let toolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
    let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let done = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneTapped))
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

  func update(value: Int, placeholder: String, onChange: ((Int) -> Void)?) {
    self.onChange = nil
    field.text = String(value)
    field.placeholder = placeholder
    self.onChange = onChange
  }

  @objc private func doneTapped() {
    field.endEditing(true)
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

// MARK: - 应用按钮行

class IrisWuApplyCell: NibLessTableViewCell {
  static let identifier = "IrisWuApplyCell"

  private let button = UIButton(type: .system)
  private var onApply: (() -> Void)? = nil

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = .clear

    button.backgroundColor = IrisWuPalette.deep
    button.setTitleColor(.white, for: .normal)
    button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
    button.layer.cornerRadius = 10
    button.translatesAutoresizingMaskIntoConstraints = false
    button.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)

    contentView.addSubview(button)
    NSLayoutConstraint.activate([
      button.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
      button.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
      button.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
      button.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
      button.heightAnchor.constraint(equalToConstant: 44),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func update(title: String, onApply: (() -> Void)?) {
    button.setTitle(title, for: .normal)
    self.onApply = onApply
  }

  @objc private func applyTapped() {
    onApply?()
  }
}

// MARK: - 页面主体

class IrisWuSettingsRootView: NibLessView {
  var onSettingsChanged: ((IrisWuSettings) -> Void)?
  var onApply: (() -> Void)?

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
    t.register(IrisWuSliderCell.self, forCellReuseIdentifier: IrisWuSliderCell.identifier)
    t.register(IrisWuToggleCell.self, forCellReuseIdentifier: IrisWuToggleCell.identifier)
    t.register(IrisWuNumberFieldCell.self, forCellReuseIdentifier: IrisWuNumberFieldCell.identifier)
    t.register(IrisWuApplyCell.self, forCellReuseIdentifier: IrisWuApplyCell.identifier)
    t.dataSource = self
    t.delegate = self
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

  private static func buildSections(settings: IrisWuSettings) -> [IrisWuSectionModel] {
    return [
      // 2. 默认输入方案（默认：吴语混合腔）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionSchema,
        footer: IrisWuL10n.footerSchema,
        rows: [
          IrisWuRow(kind: .slider(
            labels: [IrisWuL10n.schemaSuwu, IrisWuL10n.schemaLumozy],
            index: settings.defaultSchemaIndex,
            labelFontSize: 13
          )),
        ]
      ),
      // 3. 默认汉字标准（默认：吴语汉字）+ 介绍小字
      IrisWuSectionModel(
        header: IrisWuL10n.sectionStandard,
        footer: IrisWuL10n.captionWyHanzi,
        rows: [
          IrisWuRow(kind: .slider(
            labels: IrisWuL10n.charsetOptions,
            index: settings.chineseStandardIndex,
            labelFontSize: 10
          )),
        ]
      ),
      // 4. 兼容吴语协会拼音 + 5. 变体合并开关 11 个（默认全开）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionVariants,
        footer: IrisWuL10n.footerVariants,
        rows: [
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tAssociation, detail: IrisWuL10n.dAssociation, isOn: settings.associationPinyin)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tJianTuan, detail: IrisWuL10n.dJianTuan, isOn: settings.jianTuan)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tGanGuan, detail: IrisWuL10n.dGanGuan, isOn: settings.ganGuan)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tQiuQuan, detail: IrisWuL10n.dQiuQuan, isOn: settings.qiuQuan)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tDaDang, detail: IrisWuL10n.dDaDang, isOn: settings.daDang)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tZouJiu, detail: IrisWuL10n.dZouJiu, isOn: settings.zouJiu)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tLiLyu, detail: IrisWuL10n.dLiLyu, isOn: settings.liLyu)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tMaMo, detail: IrisWuL10n.dMaMo, isOn: settings.maMo)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tGuoGuo, detail: IrisWuL10n.dGuoGuo, isOn: settings.guoGuo)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tWaMai, detail: IrisWuL10n.dWaMai, isOn: settings.waMai)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tSiShu, detail: IrisWuL10n.dSiShu, isOn: settings.siShu)),
          IrisWuRow(kind: .toggle(title: IrisWuL10n.tUenAbbrev, detail: IrisWuL10n.dUenAbbrev, isOn: settings.uenAbbrev)),
        ]
      ),
      // 6. u韵变体（默认：兼容）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionURhyme,
        footer: IrisWuL10n.footerURhyme,
        rows: [
          IrisWuRow(kind: .slider(
            labels: IrisWuL10n.uRhymeOptions,
            index: settings.uRhymeVariantIndex,
            labelFontSize: 11
          )),
        ]
      ),
      // 7. 注拼音字数（默认 1）
      IrisWuSectionModel(
        header: IrisWuL10n.sectionHints,
        footer: IrisWuL10n.captionHints,
        rows: [
          IrisWuRow(kind: .numberField(value: settings.spellingHints, placeholder: IrisWuL10n.hintsPlaceholder)),
        ]
      ),
      // 应用按钮
      IrisWuSectionModel(
        header: nil,
        footer: IrisWuL10n.footerApply,
        rows: [
          IrisWuRow(kind: .apply(title: IrisWuL10n.applyButton)),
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
    case let .slider(labels, index, labelFontSize):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuSliderCell.identifier, for: indexPath)
      guard let sliderCell = cell as? IrisWuSliderCell else { return cell }
      sliderCell.update(labels: labels, index: index, labelFontSize: labelFontSize) { [weak self] newIndex in
        self?.handleSliderChange(section: indexPath.section, index: newIndex)
      }
      return sliderCell

    case let .toggle(title, detail, isOn):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuToggleCell.identifier, for: indexPath)
      guard let toggleCell = cell as? IrisWuToggleCell else { return cell }
      toggleCell.update(title: title, detail: detail, isOn: isOn) { [weak self] newValue in
        self?.handleToggleChange(section: indexPath.section, row: indexPath.row, value: newValue)
      }
      return toggleCell

    case let .numberField(value, placeholder):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuNumberFieldCell.identifier, for: indexPath)
      guard let fieldCell = cell as? IrisWuNumberFieldCell else { return cell }
      fieldCell.update(value: value, placeholder: placeholder) { [weak self] newValue in
        self?.settings.spellingHints = newValue
      }
      return fieldCell

    case let .apply(title):
      let cell = tableView.dequeueReusableCell(withIdentifier: IrisWuApplyCell.identifier, for: indexPath)
      guard let applyCell = cell as? IrisWuApplyCell else { return cell }
      applyCell.update(title: title) { [weak self] in
        self?.onApply?()
      }
      return applyCell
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
  /// 滑块变更：0 默认输入方案 / 1 默认汉字标准 / 3 u韵变体
  private func handleSliderChange(section: Int, index: Int) {
    switch section {
    case 0:
      settings.defaultSchemaIndex = index
    case 1:
      settings.chineseStandardIndex = index
    case 3:
      settings.uRhymeVariantIndex = index
    default:
      break
    }
  }

  /// 开关变更：第 2 区 0 兼容协会拼音 / 1 尖团 / 2 干官 / 3 求拳 / 4 打党 / 5 走酒 / 6 李旅 / 7 麻摩 / 8 郭国 / 9 袜麦 / 10 司书 / 11 uen
  private func handleToggleChange(section: Int, row: Int, value: Bool) {
    guard section == 2 else { return }
    switch row {
    case 0: settings.associationPinyin = value
    case 1: settings.jianTuan = value
    case 2: settings.ganGuan = value
    case 3: settings.qiuQuan = value
    case 4: settings.daDang = value
    case 5: settings.zouJiu = value
    case 6: settings.liLyu = value
    case 7: settings.maMo = value
    case 8: settings.guoGuo = value
    case 9: settings.waMai = value
    case 10: settings.siShu = value
    case 11: settings.uenAbbrev = value
    default: break
    }
  }
}
