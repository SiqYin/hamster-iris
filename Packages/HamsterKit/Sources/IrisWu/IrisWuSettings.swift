//
//  IrisWuSettings.swift
//  小鸢吴语输入法Apple版 App 端设置与方案定制生成
//
//  条件变体开关与默认方案设置：
//  - App 内设置（滑块/开关/输入框）存入 AppGroup UserDefaults，键盘与 App 共享
//  - 键盘每次启动时应用默认输入方案与默认汉字标准
//  - 拼写变体开关生成 wugniu_suwu.custom.yaml（speller/algebra + spelling_hints）
//    由主 App 重新部署后生效
//

import Foundation

/// 小鸢吴语输入法Apple版设置项集合
/// 默认值：
/// - 默认输入方案 = 吴语混合腔（wugniu_suwu）
/// - 默认汉字标准 = 吴语汉字（reset: 1，与 schema 一致）
/// - 兼容吴语协会拼音与全部变体合并开关 = 打开
/// - u韵变体 = 兼容（schema 现行处理）
/// - 注拼音字数 = 1
public struct IrisWuSettings: Equatable {
  /// 默认输入方案：0 = 吴语混合腔(wugniu_suwu)，1 = 吴语拼音文(wugniu_lumozy)
  public var defaultSchemaIndex: Int = 0

  /// 默认汉字标准：0-6，顺序见 IrisWuSettingsStore.chineseStandardOptionNames
  /// 0 Rime繁体 / 1 吴语汉字 / 2 香港繁体 / 3 台湾正体 / 4 日本新字体 / 5 大陆简体 / 6 雪萤汉字
  public var chineseStandardIndex: Int = 1

  /// 兼容吴语协会拼音（q→h、gni→nyi/ny、er→r 四条衍生规则）
  public var associationPinyin: Bool = true

  /// 尖团不分（tsi-ci tshi-chi si-shi zi-zhi 前者并入后者）
  public var jianTuan: Bool = true
  /// 干官不分（uoe 并入 oe，含 woe→ghoe）
  public var ganGuan: Bool = true
  /// 求拳不分（ieu、ioe 混）
  public var qiuQuan: Bool = true
  /// 打党不分（an、aon 混）
  public var daDang: Bool = true
  /// 走酒不分（ieu 并入 eu）
  public var zouJiu: Bool = true
  /// 李旅不分（部分 iu 并入 i）
  public var liLyu: Bool = true
  /// 麻摩不分（mu 并入 mo）
  public var maMo: Bool = true
  /// 郭国不分（ueq、oq 混，含 weq→ghoq）
  public var guoGuo: Bool = true
  /// 袜麦不分（aeq 并入 aq）
  public var waMai: Bool = true
  /// 司书不分（yu 并入 y）
  public var siShu: Bool = true
  /// uen 韵简拼（uen 可作 un）
  public var uenAbbrev: Bool = true

  /// u 韵变体：0 依苏州 / 1 依评弹音 / 2 依苏沪混合腔 / 3 依上海 / 4 兼容
  public var uRhymeVariantIndex: Int = 4

  /// 注拼音字数：0-10，0 即不备注（schema translator/spelling_hints）
  public var spellingHints: Int = 1

  /// 独立小撇键（U+0027）：在地球键与空格键之间显示独立 `'` 键，并将 Z 键默认符号改为 `` ` ``
  public var dedicatedApostropheKey: Bool = true

  /// 键盘配列：0 = 推荐布局（逗号移到空格与句号之间），1 = 小企鹅默认布局
  public var keyboardLayoutIndex: Int = 0

  /// 拼音文：句首自动大写
  public var lumozyAutoCap: Bool = true
  /// 拼音文：选词上屏与标点后自动加空格
  public var lumozyAutoSpace: Bool = true
  /// 拼音文：误按一次空格自动回缩（75ms 闪回提示），连续第二次起保留空格
  public var lumozySmartSpaceFix: Bool = true
  /// 拼音文：输入标点自动回吃前导空格
  public var lumozyPunctEatSpace: Bool = true
  /// 拼音文：默认候选项带汉字注释（true = 有註釋 / reset 0；false = 無註釋 / reset 1）
  public var lumozyDefaultComment: Bool = true

  public init(
    defaultSchemaIndex: Int = 0,
    chineseStandardIndex: Int = 1,
    associationPinyin: Bool = true,
    jianTuan: Bool = true,
    ganGuan: Bool = true,
    qiuQuan: Bool = true,
    daDang: Bool = true,
    zouJiu: Bool = true,
    liLyu: Bool = true,
    maMo: Bool = true,
    guoGuo: Bool = true,
    waMai: Bool = true,
    siShu: Bool = true,
    uenAbbrev: Bool = true,
    uRhymeVariantIndex: Int = 4,
    spellingHints: Int = 1,
    dedicatedApostropheKey: Bool = true,
    keyboardLayoutIndex: Int = 0,
    lumozyAutoCap: Bool = true,
    lumozyAutoSpace: Bool = true,
    lumozySmartSpaceFix: Bool = true,
    lumozyPunctEatSpace: Bool = true,
    lumozyDefaultComment: Bool = true
  ) {
    self.defaultSchemaIndex = defaultSchemaIndex
    self.chineseStandardIndex = chineseStandardIndex
    self.associationPinyin = associationPinyin
    self.jianTuan = jianTuan
    self.ganGuan = ganGuan
    self.qiuQuan = qiuQuan
    self.daDang = daDang
    self.zouJiu = zouJiu
    self.liLyu = liLyu
    self.maMo = maMo
    self.guoGuo = guoGuo
    self.waMai = waMai
    self.siShu = siShu
    self.uenAbbrev = uenAbbrev
    self.uRhymeVariantIndex = uRhymeVariantIndex
    self.spellingHints = spellingHints
    self.dedicatedApostropheKey = dedicatedApostropheKey
    self.keyboardLayoutIndex = keyboardLayoutIndex
    self.lumozyAutoCap = lumozyAutoCap
    self.lumozyAutoSpace = lumozyAutoSpace
    self.lumozySmartSpaceFix = lumozySmartSpaceFix
    self.lumozyPunctEatSpace = lumozyPunctEatSpace
    self.lumozyDefaultComment = lumozyDefaultComment
  }

  public func normalized() -> IrisWuSettings {
    var copy = self
    copy.defaultSchemaIndex = max(0, min(1, defaultSchemaIndex))
    copy.chineseStandardIndex = max(0, min(6, chineseStandardIndex))
    copy.uRhymeVariantIndex = max(0, min(4, uRhymeVariantIndex))
    copy.spellingHints = max(0, min(10, spellingHints))
    copy.keyboardLayoutIndex = max(0, min(1, keyboardLayoutIndex))
    return copy
  }

  public func needsRimeDeploy(comparing other: IrisWuSettings) -> Bool {
    associationPinyin != other.associationPinyin ||
      jianTuan != other.jianTuan ||
      ganGuan != other.ganGuan ||
      qiuQuan != other.qiuQuan ||
      daDang != other.daDang ||
      zouJiu != other.zouJiu ||
      liLyu != other.liLyu ||
      maMo != other.maMo ||
      guoGuo != other.guoGuo ||
      waMai != other.waMai ||
      siShu != other.siShu ||
      uenAbbrev != other.uenAbbrev ||
      uRhymeVariantIndex != other.uRhymeVariantIndex ||
      spellingHints != other.spellingHints
  }

  public func hasSameRimeConfig(as other: IrisWuSettings) -> Bool {
    !needsRimeDeploy(comparing: other) &&
      chineseStandardIndex == other.chineseStandardIndex &&
      lumozyDefaultComment == other.lumozyDefaultComment
  }
}

public enum IrisWuSettingsStore {
  /// 键盘内可切换的两个吴语方案（顺序与 schema_list 一致）
  public static let schemaIds = ["wugniu_suwu", "wugniu_lumozy"]

  /// 汉字标准七个选项的 Rime option 名（与 wugniu_suwu.schema.yaml 的 options 一一对应）
  /// 0 noop(Rime繁体) / 1 varients_wy(吴语汉字) / 2 variants_hk(香港繁体) / 3 trad_tw(台湾正体)
  /// 4 varients_jp(日本新字体) / 5 simplification(大陆简体) / 6 varients_sy(雪萤汉字)
  public static let chineseStandardOptionNames = [
    "noop", "varients_wy", "variants_hk", "trad_tw", "varients_jp", "simplification", "varients_sy",
  ]

  private enum Keys {
    static let defaultSchemaIndex = "irisWu.defaultSchemaIndex"
    static let chineseStandardIndex = "irisWu.chineseStandardIndex"
    static let associationPinyin = "irisWu.associationPinyin"
    static let jianTuan = "irisWu.jianTuan"
    static let ganGuan = "irisWu.ganGuan"
    static let qiuQuan = "irisWu.qiuQuan"
    static let daDang = "irisWu.daDang"
    static let zouJiu = "irisWu.zouJiu"
    static let liLyu = "irisWu.liLyu"
    static let maMo = "irisWu.maMo"
    static let guoGuo = "irisWu.guoGuo"
    static let waMai = "irisWu.waMai"
    static let siShu = "irisWu.siShu"
    static let uenAbbrev = "irisWu.uenAbbrev"
    static let uRhymeVariantIndex = "irisWu.uRhymeVariantIndex"
    static let spellingHints = "irisWu.spellingHints"
    static let dedicatedApostropheKey = "irisWu.dedicatedApostropheKey"
    static let keyboardLayoutIndex = "irisWu.keyboardLayoutIndex"
    static let lumozyAutoCap = "irisWu.lumozyAutoCap"
    static let lumozyAutoSpace = "irisWu.lumozyAutoSpace"
    static let lumozySmartSpaceFix = "irisWu.lumozySmartSpaceFix"
    static let lumozyPunctEatSpace = "irisWu.lumozyPunctEatSpace"
    static let lumozyDefaultComment = "irisWu.lumozyDefaultComment"
    static let sessionDefaultsVersion = "irisWu.sessionDefaultsVersion"
    static let updateDismissedVersion = "irisWu.updateDismissedVersion"
    static let updateNotifiedVersion = "irisWu.updateNotifiedVersion"
  }

  /// 从 AppGroup UserDefaults 读取（缺省即上面的默认值）
  public static func load() -> IrisWuSettings {
    let d = UserDefaults.hamster
    var s = IrisWuSettings()
    if let v = d.object(forKey: Keys.defaultSchemaIndex) as? Int { s.defaultSchemaIndex = clamp(v, 0, 1) }
    if let v = d.object(forKey: Keys.chineseStandardIndex) as? Int { s.chineseStandardIndex = clamp(v, 0, 6) }
    if let v = d.object(forKey: Keys.associationPinyin) as? Bool { s.associationPinyin = v }
    if let v = d.object(forKey: Keys.jianTuan) as? Bool { s.jianTuan = v }
    if let v = d.object(forKey: Keys.ganGuan) as? Bool { s.ganGuan = v }
    if let v = d.object(forKey: Keys.qiuQuan) as? Bool { s.qiuQuan = v }
    if let v = d.object(forKey: Keys.daDang) as? Bool { s.daDang = v }
    if let v = d.object(forKey: Keys.zouJiu) as? Bool { s.zouJiu = v }
    if let v = d.object(forKey: Keys.liLyu) as? Bool { s.liLyu = v }
    if let v = d.object(forKey: Keys.maMo) as? Bool { s.maMo = v }
    if let v = d.object(forKey: Keys.guoGuo) as? Bool { s.guoGuo = v }
    if let v = d.object(forKey: Keys.waMai) as? Bool { s.waMai = v }
    if let v = d.object(forKey: Keys.siShu) as? Bool { s.siShu = v }
    if let v = d.object(forKey: Keys.uenAbbrev) as? Bool { s.uenAbbrev = v }
    if let v = d.object(forKey: Keys.uRhymeVariantIndex) as? Int { s.uRhymeVariantIndex = clamp(v, 0, 4) }
    if let v = d.object(forKey: Keys.spellingHints) as? Int { s.spellingHints = clamp(v, 0, 10) }
    if let v = d.object(forKey: Keys.dedicatedApostropheKey) as? Bool { s.dedicatedApostropheKey = v }
    if let v = d.object(forKey: Keys.keyboardLayoutIndex) as? Int { s.keyboardLayoutIndex = clamp(v, 0, 1) }
    if let v = d.object(forKey: Keys.lumozyAutoCap) as? Bool { s.lumozyAutoCap = v }
    if let v = d.object(forKey: Keys.lumozyAutoSpace) as? Bool { s.lumozyAutoSpace = v }
    if let v = d.object(forKey: Keys.lumozySmartSpaceFix) as? Bool { s.lumozySmartSpaceFix = v }
    if let v = d.object(forKey: Keys.lumozyPunctEatSpace) as? Bool { s.lumozyPunctEatSpace = v }
    if let v = d.object(forKey: Keys.lumozyDefaultComment) as? Bool { s.lumozyDefaultComment = v }
    return s.normalized()
  }

  public static func save(_ raw: IrisWuSettings) {
    let s = raw.normalized()
    let prev = load()
    let sessionDefaultsChanged =
      prev.defaultSchemaIndex != s.defaultSchemaIndex ||
      prev.chineseStandardIndex != s.chineseStandardIndex ||
      prev.lumozyDefaultComment != s.lumozyDefaultComment
    let d = UserDefaults.hamster
    d.set(s.defaultSchemaIndex, forKey: Keys.defaultSchemaIndex)
    d.set(s.chineseStandardIndex, forKey: Keys.chineseStandardIndex)
    d.set(s.associationPinyin, forKey: Keys.associationPinyin)
    d.set(s.jianTuan, forKey: Keys.jianTuan)
    d.set(s.ganGuan, forKey: Keys.ganGuan)
    d.set(s.qiuQuan, forKey: Keys.qiuQuan)
    d.set(s.daDang, forKey: Keys.daDang)
    d.set(s.zouJiu, forKey: Keys.zouJiu)
    d.set(s.liLyu, forKey: Keys.liLyu)
    d.set(s.maMo, forKey: Keys.maMo)
    d.set(s.guoGuo, forKey: Keys.guoGuo)
    d.set(s.waMai, forKey: Keys.waMai)
    d.set(s.siShu, forKey: Keys.siShu)
    d.set(s.uenAbbrev, forKey: Keys.uenAbbrev)
    d.set(s.uRhymeVariantIndex, forKey: Keys.uRhymeVariantIndex)
    d.set(s.spellingHints, forKey: Keys.spellingHints)
    d.set(s.dedicatedApostropheKey, forKey: Keys.dedicatedApostropheKey)
    d.set(s.keyboardLayoutIndex, forKey: Keys.keyboardLayoutIndex)
    d.set(s.lumozyAutoCap, forKey: Keys.lumozyAutoCap)
    d.set(s.lumozyAutoSpace, forKey: Keys.lumozyAutoSpace)
    d.set(s.lumozySmartSpaceFix, forKey: Keys.lumozySmartSpaceFix)
    d.set(s.lumozyPunctEatSpace, forKey: Keys.lumozyPunctEatSpace)
    d.set(s.lumozyDefaultComment, forKey: Keys.lumozyDefaultComment)
    if sessionDefaultsChanged {
      d.set(d.integer(forKey: Keys.sessionDefaultsVersion) + 1, forKey: Keys.sessionDefaultsVersion)
    }
  }

  public static func bumpSessionDefaultsVersion() {
    let d = UserDefaults.hamster
    d.set(d.integer(forKey: Keys.sessionDefaultsVersion) + 1, forKey: Keys.sessionDefaultsVersion)
  }

  public static func sessionDefaultsVersion() -> Int {
    UserDefaults.hamster.integer(forKey: Keys.sessionDefaultsVersion)
  }

  public static func dismissedUpdateVersion() -> String {
    UserDefaults.hamster.string(forKey: Keys.updateDismissedVersion) ?? ""
  }

  public static func setDismissedUpdateVersion(_ version: String) {
    UserDefaults.hamster.set(version, forKey: Keys.updateDismissedVersion)
  }

  public static func notifiedUpdateVersion() -> String {
    UserDefaults.hamster.string(forKey: Keys.updateNotifiedVersion) ?? ""
  }

  public static func setNotifiedUpdateVersion(_ version: String) {
    UserDefaults.hamster.set(version, forKey: Keys.updateNotifiedVersion)
  }

  private static func clamp(_ v: Int, _ lo: Int, _ hi: Int) -> Int {
    return max(lo, min(hi, v))
  }
}

/// 拼写运算（speller/algebra）生成器
/// 规则行与 wugniu_suwu.schema.yaml 原文件逐行对应，仅按开关增删：
/// - 「容差 au => ao」「容差 ao => oa」永不启用（App 不提供开关）
/// - 「容差 oe => eo」由本生成器默认启用（schema 文件中保持注释原样，不改动）
/// - 其余固定行（简拼、c组声母加 i、介音主元音顺序相调等）原样启用
public enum IrisWuSpellingAlgebra {
  public static func lines(_ s: IrisWuSettings) -> [String] {
    var l: [String] = []

    // xform - 改写（不共存）
    l.append("xform/^([bcdfghjklpqstvwxyz])$/$1_/")
    l.append("xform/\\d//")

    // 兼容吳語協會式拼音
    if s.associationPinyin {
      l.append("derive/q/h/")
      l.append("derive/gni(?=[nqh]|\\d|\\b)/nyi/")
      l.append("derive/gni(?=[aoue])/ny/")
      l.append("derive/er/r/")
    }

    // 尖團弗分
    if s.jianTuan {
      l.append("derive/ts(h?)i/c$1i/")
      l.append("derive/^(s|z)i/$1hi/")
    }
    // 干官弗分
    if s.ganGuan {
      l.append("derive/uoe/oe/")
      l.append("derive/woe/ghoe/")
    }
    // 求拳弗分
    if s.qiuQuan {
      l.append("derive/(?<=[yi])eu/oe/")
    }
    // 打黨弗分
    if s.daDang {
      l.append("derive/aon/an/")
      l.append("derive/an/aon/")
    }
    // 走酒弗分
    if s.zouJiu {
      l.append("derive/ieu/eu/")
    }
    // 李旅弗分
    if s.liLyu {
      l.append("derive/(?<=[szhl])iu/i/")
    }
    // 麻摩弗分
    if s.maMo {
      l.append("derive/mu/mo/")
    }
    // 郭國弗分
    if s.guoGuo {
      l.append("derive/ueq/oq/")
      l.append("derive/weq/ghoq/")
    }

    // u韻變體 + wu音變体（滑块五档）
    switch s.uRhymeVariantIndex {
    case 0:
      // 依苏州：pu phu mu fu vu 不变；tu thu du nu lu ku khu gu ngu hu wu tsu tshu su zu
      // → tou thou dou nou lou kou khou gou ngou hou ghou tsou tshou sou zou
      l.append("derive/(?<=[tdnlkghngsz])u(?=$)/ou/")
      l.append("derive/wu/ghou/")
    case 1:
      // 依评弹音：上述全部（含 pu phu mu fu vu）转为 -ou，wu→ghou
      l.append("derive/(?<=[pmfvtdnlkghngsz])u(?=$)/ou/")
      l.append("derive/wu/ghou/")
    case 2:
      // 依苏沪混合腔：tu thu du nu lu ku khu gu ngu hu tsu tshu su zu 转为 -ou，wu 不变
      l.append("derive/(?<=[tdnlkghngsz])u(?=$)/ou/")
    case 3:
      // 依上海：均不变（两条规则都不启用）
      break
    default:
      // 兼容：schema 现行处理，两条规则完全启用（u 和 ou、wu/ghou 均兼容）
      l.append("derive/u/ou/")
      l.append("derive/wu/ghou/")
    }

    // 襪麥弗分
    if s.waMai {
      l.append("derive/ae(?=q|h)/a/")
    }
    // 司書弗分
    if s.siShu {
      l.append("derive/(?<=[szh])yu/y/")
    }

    // 簡拼
    l.append("abbrev/^([a-z]).+$/$1/")
    l.append("abbrev/^([pmtnlszckg]h|gn|ng|tsh?|dz).+$/$1/")
    // uen韻簡拼
    if s.uenAbbrev {
      l.append("derive/uen/un/")
    }
    // 容差 au => ao（按需求不启用，App 也不提供开关）
    // c組聲母後自動加i
    l.append("derive/^(c|j|gn|[csz]h)i(?=[aoue])/$1/")
    // 容差 介音、主元音順序相調
    l.append("derive/^(.+)([iu])([aeou])([euonqh])$/$1$3$2$4/")
    // 容差 oe => eo（按需求默认启用）
    l.append("derive/oe/eo/")
    // 容差 ao => oa（按需求不启用，App 也不提供开关）

    return l
  }
}

/// 方案定制文件写入器
/// 写入沙盒 userData 目录（主 App 部署使用），部署后由部署流程自动同步到 AppGroup 供键盘使用
public enum IrisWuRimeConfigWriter {
  /// 生成 wugniu_suwu.custom.yaml 全文（YAML 单引号标量，规则行内无单引号，无需转义）
  public static func customYamlText(_ raw: IrisWuSettings) -> String {
    let s = raw.normalized()
    var text = ""
    text += "# 小鸢吴语输入法Apple版：本文件由 App 根据设置自动生成，请勿手工修改\n"
    text += "patch:\n"
    text += "  speller/algebra:\n"
    for line in IrisWuSpellingAlgebra.lines(s) {
      text += "    - '\(line)'\n"
    }
    text += "  translator/spelling_hints: \(s.spellingHints)\n"
    text += "  switches/@3/reset: \(s.chineseStandardIndex)\n"
    return text
  }

  /// 生成 wugniu_lumozy.custom.yaml 全文
  /// wugniu_lumozy.schema.yaml switches[1] 为 lumozy_comment（0 = 有註釋, 1 = 無註釋）
  public static func lumozyCustomYamlText(_ raw: IrisWuSettings) -> String {
    let s = raw.normalized()
    let resetVal = s.lumozyDefaultComment ? 0 : 1
    var text = ""
    text += "# 小鸢吴语输入法Apple版：本文件由 App 根据设置自动生成，请勿手工修改\n"
    text += "patch:\n"
    text += "  switches/@1/reset: \(resetVal)\n"
    return text
  }

  /// 写入沙盒 userData 目录，返回 wugniu_suwu.custom.yaml URL
  @discardableResult
  public static func writeUserConfig(_ s: IrisWuSettings) throws -> URL {
    let dir = FileManager.sandboxUserDataDirectory
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: nil)
    let lumozyUrl = dir.appendingPathComponent("wugniu_lumozy.custom.yaml")
    try lumozyCustomYamlText(s).data(using: .utf8)?.write(to: lumozyUrl, options: .atomic)
    let url = dir.appendingPathComponent("wugniu_suwu.custom.yaml")
    try customYamlText(s).data(using: .utf8)?.write(to: url, options: .atomic)
    return url
  }
}
