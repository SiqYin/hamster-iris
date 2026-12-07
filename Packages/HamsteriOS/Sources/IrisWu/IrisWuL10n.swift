//
//  IrisWuL10n.swift
//  小鸢吴语输入法Apple版 App 界面四语（简体中文/繁體中文/English/日本語）
//
//  语言策略：系统首选语言属于四种之一时直接采用，否则回退简体中文。
//  术语统一规定（用户裁定）：
//  - 吴语 = Shanghainese / 呉越語
//  - 吴语汉字 = Shanghainese Chinese / 呉越語漢字
//  - 雪萤汉字 = SiqYin Chinese / 雪螢漢字
//

import Foundation

enum IrisWuLanguage {
  case zhHans
  case zhHant
  case en
  case ja
}

enum IrisWuL10n {
  static var language: IrisWuLanguage {
    for id in Locale.preferredLanguages {
      if id.hasPrefix("zh") {
        if id.contains("Hant") || id.contains("-HK") || id.contains("-TW") || id.contains("-MO") {
          return .zhHant
        }
        return .zhHans
      }
      if id.hasPrefix("en") { return .en }
      if id.hasPrefix("ja") { return .ja }
    }
    return .zhHans
  }

  private static func t(_ zhHans: String, _ zhHant: String, _ en: String, _ ja: String) -> String {
    switch language {
    case .zhHans: return zhHans
    case .zhHant: return zhHant
    case .en: return en
    case .ja: return ja
    }
  }

  // MARK: 页面

  static var pageTitle: String {
    t("小鸢设置", "小鳶設置", "Iris Wu Settings", "小鳶設定")
  }

  // MARK: 默认输入方案

  static var sectionSchema: String {
    t("默认输入方案", "默認輸入方案", "Default Input Schema", "既定入力スキーム")
  }

  static var schemaSuwu: String {
    t("吴语混合腔", "吳語混合腔", "Shanghainese Mixed", "呉越語混合腔")
  }

  static var schemaLumozy: String {
    t("吴语拼音文", "吳語拼音文", "Shanghainese Pinyin", "呉越語ピンイン")
  }

  static var footerSchema: String {
    t(
      "默认输入方案在键盘内可临时切换；切换到其他输入法再切回小鸢吴语输入法Apple版时，将自动回归此处设定的默认方案。",
      "默認輸入方案在鍵盤內可臨時切換；切換到其他輸入法再切回小鳶吳語輸入法Apple版時，將自動回歸此處設定的默認方案。",
      "The default schema can be switched temporarily in the keyboard; when you switch away to another keyboard and come back, it resets to the default chosen here.",
      "既定スキームはキーボード内で一時的に切り替えできます。他の入力方法へ切り替えて戻ると、ここで設定した既定スキームに戻ります。"
    )
  }

  // MARK: 默认汉字标准

  static var sectionStandard: String {
    t("默认汉字标准", "默認漢字標準", "Default Chinese Standard", "既定漢字規範")
  }

  static var charsetOptions: [String] {
    switch language {
    case .zhHans:
      return ["Rime繁体", "吴语汉字", "香港繁体", "台湾正体", "日本新字体", "大陆简体", "雪萤汉字"]
    case .zhHant:
      return ["Rime繁體", "吳語漢字", "香港繁體", "臺灣正體", "日本新字體", "大陸簡體", "雪螢漢字"]
    case .en:
      return ["Rime Trad.", "Shanghainese Chinese", "HK Trad.", "Taiwan", "Shinjitai", "Simplified", "SiqYin Chinese"]
    case .ja:
      return ["Rime繁体字", "呉越語漢字", "香港繁体字", "台湾正体", "日本新字体", "大陸簡体字", "雪螢漢字"]
    }
  }

  static var captionWyHanzi: String {
    t(
      "吴语汉字是照吴文用字标准做了专门优化搭适配的大陆繁体标准汉字，建议使用。",
      "吳語漢字是照吳文用字標準做了專門優化搭適配的大陸繁體標準漢字，建議使用。",
      "Shanghainese Chinese is the Mainland-traditional hanzi standard specially optimized and adapted for the Shanghainese written standard. Recommended.",
      "呉越語漢字は、呉文用字標準に合わせて大陸の繁体字を專門的に最適化・適配したもので、推奨します。"
    )
  }

  // MARK: 拼音变体

  static var sectionVariants: String {
    t("拼音变体（默认全开）", "拼音變體（默認全開）", "Spelling Variants (on by default)", "拼音変種（既定で全てオン）")
  }

  static var footerVariants: String {
    t(
      "以下开关默认全部打开，对应吴语拼音的模糊容差；关闭后仅接受标准吴拼写法。",
      "以下開關默認全部打開，對應吳語拼音的模糊容差；關閉後僅接受標準吳拼寫法。",
      "The toggles below are on by default and provide fuzzy tolerance for Shanghainese spelling; turning one off restricts input to the standard spelling.",
      "以下のスイッチは既定で全てオンで、呉越語ピンインの曖昧許容に対応します。オフにすると標準表記のみ受け付けます。"
    )
  }

  static var tAssociation: String {
    t("兼容吴语协会拼音", "兼容吳語協會拼音", "Wugniu Society Pinyin compatible", "呉越語協会式拼音互換")
  }

  static var dAssociation: String {
    t("q→h、gni→nyi/ny、er→r", "q→h、gni→nyi/ny、er→r", "q→h, gni→nyi/ny, er→r", "q→h、gni→nyi/ny、er→r")
  }

  static var tJianTuan: String {
    t("尖团不分", "尖團不分", "Sharp–rounded merger", "尖団不分")
  }

  static var dJianTuan: String {
    t("tsi-ci tshi-chi si-shi zi-zhi 前者并入后者", "tsi-ci tshi-chi si-shi zi-zhi 前者併入後者", "tsi-ci tshi-chi si-shi zi-zhi (former into latter)", "tsi-ci tshi-chi si-shi zi-zhi（前者を後者へ統合）")
  }

  static var tGanGuan: String {
    t("干官不分", "干官不分", "Gan–guan merger", "干官不分")
  }

  static var dGanGuan: String {
    t("uoe 并入 oe", "uoe 併入 oe", "uoe merges into oe", "uoe を oe に統合")
  }

  static var tQiuQuan: String {
    t("求拳不分", "求拳不分", "Qiu–quan merger", "求拳不分")
  }

  static var dQiuQuan: String {
    t("ieu、ioe 混", "ieu、ioe 混", "ieu and ioe mixed", "ieu・ioe 混同")
  }

  static var tDaDang: String {
    t("打党不分", "打黨不分", "Da–dang merger", "打党不分")
  }

  static var dDaDang: String {
    t("an、aon 混", "an、aon 混", "an and aon mixed", "an・aon 混同")
  }

  static var tZouJiu: String {
    t("走酒不分", "走酒不分", "Zou–jiu merger", "走酒不分")
  }

  static var dZouJiu: String {
    t("ieu 并入 eu", "ieu 併入 eu", "ieu merges into eu", "ieu を eu に統合")
  }

  static var tLiLyu: String {
    t("李旅不分", "李旅不分", "Li–lyu merger", "李旅不分")
  }

  static var dLiLyu: String {
    t("部分 iu 并入 i", "部分 iu 併入 i", "some iu merges into i", "一部の iu を i に統合")
  }

  static var tMaMo: String {
    t("麻摩不分", "麻摩不分", "Ma–mo merger", "麻摩不分")
  }

  static var dMaMo: String {
    t("mu 并入 mo", "mu 併入 mo", "mu merges into mo", "mu を mo に統合")
  }

  static var tGuoGuo: String {
    t("郭国不分", "郭國不分", "Guo–gueq merger", "郭国不分")
  }

  static var dGuoGuo: String {
    t("ueq、oq 混", "ueq、oq 混", "ueq and oq mixed", "ueq・oq 混同")
  }

  static var tWaMai: String {
    t("袜麦不分", "襪麥不分", "Waq–maq merger", "袜麦不分")
  }

  static var dWaMai: String {
    t("aeq 并入 aq", "aeq 併入 aq", "aeq merges into aq", "aeq を aq に統合")
  }

  static var tSiShu: String {
    t("司书不分", "司書不分", "Sy–shy merger", "司书不分")
  }

  static var dSiShu: String {
    t("yu 并入 y", "yu 併入 y", "yu merges into y", "yu を y に統合")
  }

  static var tUenAbbrev: String {
    t("uen 韵简拼", "uen 韻簡拼", "uen abbreviation", "uen韻簡拼")
  }

  static var dUenAbbrev: String {
    t("uen 可作 un", "uen 可作 un", "uen may be typed as un", "uen は un でも入力可")
  }

  // MARK: u 韵变体

  static var sectionURhyme: String {
    t("u 韵变体", "u 韻變體", "U-rhyme Variants", "u韻変体")
  }

  static var uRhymeOptions: [String] {
    switch language {
    case .zhHans:
      return ["依苏州", "依评弹音", "依苏沪混合腔", "依上海", "兼容"]
    case .zhHant:
      return ["依蘇州", "依評彈音", "依蘇滬混合腔", "依上海", "兼容"]
    case .en:
      return ["Suzhou", "Pingtan", "Su-Hu Mixed", "Shanghai", "Compatible"]
    case .ja:
      return ["蘇州準拠", "評弾音準拠", "蘇滬混合腔準拠", "上海準拠", "互換"]
    }
  }

  static var footerURhyme: String {
    t(
      "对应方案中的 u 韵变体与 wu 音变体规则；默认「兼容」，即 u/ou 与 wu/ghou 双向兼容。",
      "對應方案中的 u 韻變體與 wu 音變体規則；默認「兼容」，即 u/ou 與 wu/ghou 雙向兼容。",
      "Corresponds to the u-rhyme and wu-syllable variant rules in the schema; \"Compatible\" keeps both directions enabled as upstream.",
      "スキーマ内の u 韻変体・wu 音変体規則に対応。既定の「互換」は u/ou と wu/ghou の双方を許容します。"
    )
  }

  // MARK: 注拼音字数

  static var sectionHints: String {
    t("注拼音字数", "註拼音字數", "Pinyin Annotation Count", "ピンイン注記字数")
  }

  static var hintsPlaceholder: String {
    t("0-10", "0-10", "0-10", "0-10")
  }

  static var captionHints: String {
    t(
      "可以自行填写 0 至 10 间任一数字，0 即不备注。",
      "可以自行填寫 0 至 10 間任一數字，0 即不備註。",
      "Enter any number from 0 to 10; 0 disables the annotation.",
      "0〜10 の任意の数値を入力できます。0 で注記しません。"
    )
  }

  // MARK: 应用

  static var applyButton: String {
    t("应用并重新部署", "應用並重新部署", "Apply & Redeploy", "適用して再配置")
  }

  static var footerApply: String {
    t(
      "拼音变体与注拼音字数需点击上方按钮重新部署后生效；默认输入方案与默认汉字标准在下次进入键盘时生效。",
      "拼音變體與註拼音字數需點擊上方按鈕重新部署後生效；默認輸入方案與默認漢字標準在下次進入鍵盤時生效。",
      "Spelling variants and the annotation count take effect after tapping Apply & Redeploy; the default schema and Chinese standard apply on next keyboard activation.",
      "拼音変種と注記字数は「適用して再配置」の後に有効になります。既定スキームと漢字規範は次回キーボード起動時に適用されます。"
    )
  }

  static var fieldDone: String {
    t("完成", "完成", "Done", "完了")
  }
}
