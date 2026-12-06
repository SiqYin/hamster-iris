# 小鸢吴语输入法（Iris Wu Keyboard）

<div align="center">
    <picture>
        <source media="(prefers-color-scheme: dark)" srcset=".github/assets/hero-dark.png">
        <img width="200" height="200" alt="小鸢吴语输入法" src=".github/assets/hero-light.png">
    </picture>
    <h1>小鸢吴语输入法</h1>
    <p><b>基于仓输入法 Hamster 魔改的 iOS 吴语键盘：只内置吴语两方案，带全量搜狗词表。</b></p>
</div>

**小鸢吴语输入法**是 [仓输入法 Hamster](https://github.com/imfuxiao/Hamster)（MIT）的第三方修改版：
Keyboard Extension 内直连 librime 引擎，离线输入；方案与词库全部内置，装好即用。

- 与安卓版 [小鸢输入法（fcitx5-iris）](https://github.com/SiqYin/fcitx5-iris) 同源的鸢尾纹章 logo 与方案数据（当前基于安卓版 **1.0.4** 同步的词库内容）
- 本仓库当前版本：**0.1.1（试用版，未签名 IPA）**
- **App 内设置页（v0.1.1+）**：默认输入方案/默认汉字标准滑块、兼容吴语协会拼音、11 个变体合并开关、u 韵变体五档、注拼音字数；界面语言随系统（简体中文/繁體中文/English/日本語），蓝色系配色

## 内置方案（仅此两个）

| 方案 | schema | 说明 |
|---|---|---|
| 吴语·苏沪混合腔 | `wugniu_suwu` | **默认方案** |
| 吴语拼音文 | `wugniu_lumozy` | 汉字 ⇄ 拼音文互换（复用 `wugniu_suwu` 词典） |

词库构成（与安卓版一致，未做删减）：

- 吴语主词典 `wugniu_suwu.dict.yaml` + 吴语小词库 `wuphin.word/map/phrases` + `sougouciku`
- **全量搜狗词表** `luna_pinyin.sogou.dict.yaml`（104 万词条，独立编译共享，script_translator 引用）
- 反查依赖：`luna_pinyin`（`q` 普通话拼音反查）、`stroke`（`x` 笔画反查）、`essay.txt` 八股文语料
- 吴语简繁转换 `opencc/`（s2wy/t2wy 等）与 `lua/lumozy.lua`

西安话两方案（城区音/南郊音）不在 iOS 版中，请使用安卓版。

## 安装（试用版，需自签）

Release 中的 IPA 为**未签名包**，安装任选其一：

1. **Sideloadly**（Windows/macOS）：连接 iPhone，拖入 IPA，输入 Apple ID 自签安装（7 天有效期，免费账号）
2. **AltStore / SideStore**：同上，支持自动续签
3. **爱思助手**：自签安装
4. 持 Apple Developer 账号：用 Xcode / AltStore 个人签名，或走 TestFlight（上架后）

系统要求：iOS 15.0+。

**首次使用流程**：安装后先打开 App（首次启动自动部署方案，搜狗全量词表 104 万条首次编译需要数分钟，请耐心等待完成）→ 系统设置 → 键盘 → 添加「小鸢吴语键盘」→ 即可输入。

## 构建

推送 main 或 tag 自动触发 [.github/workflows/release.yml](.github/workflows/release.yml)（GitHub Actions macOS runner）：
下载/使用仓库内预编译 Frameworks（librime 等七个 xcframework）→ `make schema` 打包内置方案 → `xcodebuild archive` 未签名归档 → 生成 IPA；打 `v*` tag 时自动发布到 Release。

本地构建需 macOS + Xcode 15+：`make schema` 后 `xcodebuild archive -scheme Hamster`。

## 授权与致谢

- [Hamster](https://github.com/imfuxiao/Hamster) —— 本仓库的工程基础，MIT（保留其 [LICENSE.txt](LICENSE.txt) 与 [LICENSING.md](LICENSING.md) 全文）
- 吴语方案与词库：[SiqYin/wugniu_suwu](https://github.com/SiqYin/wugniu_suwu)（蘇州吳語輸入法原版：予安；修改与搜狗词表整理：雪螢）
- `luna_pinyin` / `stroke` / `essay`：[rime 官方仓库](https://github.com/rime)（LGPL-3.0，以数据形式分发，源码公开）
- OpenCC 词典：Apache-2.0；基础共享配置：[rime-base-shared-support](https://github.com/imfuxiao/rime-base-shared-support)（MIT）

详细授权沿革见 [LICENSING.md](LICENSING.md)。
