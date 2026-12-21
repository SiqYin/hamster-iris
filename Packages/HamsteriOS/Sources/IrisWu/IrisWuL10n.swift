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

  // MARK: 拼音文默认汉字注释

  static var sectionLumozyComment: String {
    t("拼音文默认汉字注释", "拼音文默認漢字註釋", "Wu Pinyin Hanzi Annotations", "ピンイン既定漢字注釈")
  }

  static var lumozyCommentOn: String {
    t("有汉字注释", "有漢字註釋", "With Hanzi", "漢字注釈あり")
  }

  static var lumozyCommentOff: String {
    t("无汉字注释", "無漢字註釋", "No Hanzi", "漢字注釈なし")
  }

  static var footerLumozyComment: String {
    t(
      "决定吴语拼音文候选项默认是否附带对应汉字注释；出厂默认为有汉字注释，键盘内亦可临时切换。",
      "決定吳語拼音文候選項默認是否附帶對應漢字註釋；出廠默認為有漢字註釋，鍵盤內亦可臨時切換。",
      "Controls whether Shanghainese Pinyin candidates show Hanzi annotations by default. Factory default is on; can be toggled temporarily in the keyboard.",
      "呉越語ピンイン候補に既定で対応漢字の注釈を表示するかを設定します（工場出荷時は注釈あり、キーボード内で一時切替可）。"
    )
  }

  // MARK: 键盘布局

  static var sectionKeyboardLayout: String {
    t("键盘布局", "鍵盤佈局", "Keyboard Layout", "キーボード配列")
  }

  static var tDedicatedApostrophe: String {
    t("独立小撇键（'）", "獨立小撇鍵（'）", "Dedicated Apostrophe Key (')", "独立アポストロフィキー（'）")
  }

  static var dDedicatedApostrophe: String {
    t(
      "开启时在地球键与空格键之间显示独立 U+0027 键，并将 Z 键默认符号改为 `；关闭则恢复原布局由 Z 键输入小撇。拼音文中 ' 永久参与词首第 1 调（如 'ciba）与特定声母阴调（如 m'ehau、gn'iu）选词联想（不随开关变化）。",
      "開啟時在地球鍵與空格鍵之間顯示獨立 U+0027 鍵，並將 Z 鍵默認符號改為 `；關閉則恢復原佈局由 Z 鍵輸入小撇。拼音文中 ' 永久參與詞首第 1 調（如 'ciba）與特定聲母陰調（如 m'ehau、gn'iu）選詞聯想（不隨開關變化）。",
      "Shows a dedicated ' (U+0027) key between Globe and Space and changes Z's default symbol to `. Turning off restores the standard layout with ' on Z. In Shanghainese Pinyin, ' always joins candidate lookup for word-initial tone 1 ('ciba) and sonorant yin tones (m'ehau, gn'iu).",
      "オン時は地球キーとスペースキーの間に独立 '（U+0027）キーを表示し、Z キーの既定記号を ` に変更します（オフ時は元の配列・Z キーで ' を入力）。ピンイン文では ' は常時候補検索に参加します（語頭1声 'ciba や m'ehau 等）。"
    )
  }

  static var keyboardLayoutRecommended: String {
    t("推荐布局", "推薦佈局", "Recommended", "おすすめ配列")
  }

  static var keyboardLayoutDefault: String {
    t("小企鹅默认布局", "小企鵝默認佈局", "Fcitx5 Default", "Fcitx5 既定配列")
  }

  static var footerKeyboardLayout: String {
    t(
      "推荐布局将逗号键移到空格与句号之间，地球键与小撇键紧贴数字切换键；小企鹅默认布局保持原版键位。",
      "推薦佈局將逗號鍵移到空格與句號之間，地球鍵與小撇鍵緊貼數字切換鍵；小企鵝默認佈局保持原版鍵位。",
      "Recommended moves the comma key between Space and Period, placing the Globe and Apostrophe keys next to ?123; Fcitx5 Default keeps the original arrangement.",
      "おすすめ配列はコンマキーをスペースとピリオドの間に移動し、地球キーとアポストロフィキーを ?123 の隣に配置します。Fcitx5 既定配列は元の配置のままです。"
    )
  }

  // MARK: 拼音文智能辅助

  static var sectionLumozyAssist: String {
    t("拼音文智能辅助（默认全开）", "拼音文智能輔助（默認全開）", "Pinyin Smart Assist (on by default)", "ピンインスマート補助（既定で全てオン）")
  }

  static var footerLumozyAssist: String {
    t(
      "以下功能由小鸢输入法宿主直接接管，仅在「吴语拼音文」方案的非西文模式下生效。",
      "以下功能由小鳶輸入法宿主直接接管，僅在「吳語拼音文」方案的非西文模式下生效。",
      "Handled directly by the IME host and active only in Shanghainese Pinyin mode.",
      "これらの機能は入力メソッド本体が制御し、「呉越語ピンイン」の非英字モードでのみ有効です。"
    )
  }

  static var tLumozyAutoCap: String {
    t("句首自动大写", "句首自動大寫", "Auto-Capitalize Sentence Start", "文頭自動大文字化")
  }

  static var dLumozyAutoCap: String {
    t(
      "光标位于句首时自动开启虚拟键盘 Shift，首字母输入并上屏自动恢复小写。",
      "游標位於句首時自動開啟虛擬鍵盤 Shift，首字母輸入並上屏自動恢復小寫。",
      "Automatically engages Shift at the start of a sentence and restores lowercase after the initial letter.",
      "カーソルが文頭にあるとき自動的に Shift をオンにし、頭文字入力後は小文字に戻ります。"
    )
  }

  static var tLumozyAutoSpace: String {
    t("词间自动空格", "詞間自動空格", "Auto-Space Between Words", "語間自動スペース")
  }

  static var dLumozyAutoSpace: String {
    t(
      "选词上屏及部分标点后自动补齐空格。",
      "選詞上屏及部分標點後自動補齊空格。",
      "Automatically inserts a trailing space after committing a word or supported punctuation.",
      "語の確定後および一部の句読点後に自動でスペースを補います。"
    )
  }

  static var tLumozySmartSpaceFix: String {
    t("误按空格自动纠错", "誤按空格自動糾錯", "Smart Accidental Space Fix", "誤スペース自動修正")
  }

  static var dLumozySmartSpaceFix: String {
    t(
      "词后已有自动空格时，误按一次空格先闪一格再迅速回正；连续第二次起正常空格。",
      "詞後已有自動空格時，誤按一次空格先閃一格再迅速回正；連續第二次起正常空格。",
      "Flashes once then snaps back if Space is pressed once right after an auto-space; pressing Space a second time inserts normally.",
      "自動スペース直後に誤ってスペースを1回押すと一瞬進んで戻り、2回目以降は通常どおりスペースを入力します。"
    )
  }

  static var tLumozyPunctEatSpace: String {
    t("标点前回吃空格", "標點前回吃空格", "Auto-Eat Space Before Punctuation", "句読点前のスペース自動削除")
  }

  static var dLumozyPunctEatSpace: String {
    t(
      "输入标点时自动清除前方的词间自动空格，使标点紧贴词尾。",
      "輸入標點時自動清除前方的詞間自動空格，使標點緊貼詞尾。",
      "Removes the preceding auto-space before inserting punctuation.",
      "句読点入力時に直前の自動スペースを自動で削除し、語の直後に続けます。"
    )
  }

  // MARK: 实时生效与恢复出厂设定

  static var footerApply: String {
    t(
      "本页所有设置修改后自动实时生效，无需额外再配置或点击应用按钮。",
      "本頁所有設置修改後自動即時生效，無需額外再配置或點擊應用按鈕。",
      "All changes on this page apply automatically in real time—no manual redeploy button needed.",
      "この画面のすべての設定変更は自動的にリアルタイムで適用され、手動の再配置操作は不要です。"
    )
  }

  static var resetFactoryButton: String {
    t("恢复出厂设定", "恢復出廠設定", "Restore Factory Defaults", "工場出荷状態に戻す")
  }

  static var resetConfirmTitle: String {
    t("恢复出厂设定？", "恢復出廠設定？", "Restore Factory Defaults?", "工場出荷状態に戻しますか？")
  }

  static var resetConfirmMessage: String {
    t(
      "将把输入方案、拼音文注释、键盘布局、智能辅助、汉字标准（吴语汉字）、拼音变体、u 韵变体与注拼音字数全部恢复为默认设置并实时生效。",
      "將把輸入方案、拼音文註釋、鍵盤佈局、智能輔助、漢字標準（吳語漢字）、拼音變體、u 韻變體與註拼音字數全部恢復為默認設置並即時生效。",
      "Resets default schema, Pinyin Hanzi annotations, keyboard layout, smart assist, Chinese standard (Shanghainese Chinese), spelling variants, u-rhyme variant, and annotation count to defaults immediately.",
      "入力スキーム、漢字注釈、配列、スマート補助、漢字規範（呉越語漢字）、拼音変種、u韻変体、注記字数をすべて既定値に戻し、即時適用します。"
    )
  }

  static var resetConfirmAction: String {
    t("恢复默认", "恢復默認", "Restore", "元に戻す")
  }

  static var cancelAction: String {
    t("取消", "取消", "Cancel", "キャンセル")
  }

  static var resetDoneBanner: String {
    t("已恢复出厂设定", "已恢復出廠設定", "Factory defaults restored", "工場出荷状態に戻しました")
  }

  // MARK: 更新检测

  static var updateFoundTitle: String {
    t("发现新版本", "發現新版本", "New Version Available", "新しいバージョンが見つかりました")
  }

  static func updateFoundMessage(version: String) -> String {
    let ver = version.hasPrefix("v") ? version : "v\(version)"
    return t(
      "检测到新版本 \(ver)，是否前往下载更新？",
      "檢測到新版本 \(ver)，是否前往下載更新？",
      "Version \(ver) is available. Go to download?",
      "新しいバージョン \(ver) が公開されています。ダウンロードページを開きますか？"
    )
  }

  static var updateActionNow: String {
    t("更新", "更新", "Update", "更新")
  }

  static var updateActionLater: String {
    t("暂不更新", "暫不更新", "Not Now", "今はしない")
  }

  static var updateNotificationTitle: String {
    t("发现新版本", "發現新版本", "Update Available", "アップデートのお知らせ")
  }

  static func updateNotificationBody(version: String) -> String {
    let ver = version.hasPrefix("v") ? version : "v\(version)"
    return t(
      "小鸢吴语输入法有新版本 \(ver) 可供下载。",
      "小鳶吳語輸入法有新版本 \(ver) 可供下載。",
      "Iris Wu Input \(ver) is now available on GitHub.",
      "小鳶呉越語入力法の新バージョン \(ver) がダウンロード可能です。"
    )
  }

  static var fieldDone: String {
    t("完成", "完成", "Done", "完了")
  }
}
