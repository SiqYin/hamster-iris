# 小鸢吴语输入法Apple版 v0.2.3（试用版）

基于仓输入法 Hamster（MIT）魔改的 iOS 吴语键盘，本轮完整同步上游 [wugniu_suwu](https://github.com/SiqYin/wugniu_suwu)（截至 `f27c6d07`，10 次提交）与安卓版 [fcitx5-iris v1.2.3](https://github.com/SiqYin/fcitx5-iris) 的全部改动，保持双端功能与内容完全同步。

## v0.2.3 新增与改进

### 同步上游词库
- **`wugniu_suwu.dict.yaml` 新增 9 条字音**：`覗 zy6`、`杓 piau1`、`杓 zoq8`、`麀 ieu1`、`鷰 ie5`、`洖 hoe5`、`玢 pin1`、`躃 phiq7`、`躄 phiq7`，按共享搜狗表惯例保持移除 `luna_pinyin.sogou` 导入行。
- 上游 `wugniuji.ico` 更新为新版鸢尾纹章任务栏图标并删除 `wugniuji.png`（iOS 端不含该图标文件，无需变更）；上游 `sougouciku.dict.yaml` 仅改写行尾，正文与本地逐字节一致。

## 沿用 v0.2.2 / v0.2.1 / v0.2.0 核心特性

- **拼音文全读音展开与 reverse db 修复**：用 simplifier 之前的原字查 reverse db，按 schema 拼写规则完整枚举同词多音全部拼法；按 `shared_data_dir/build` → `user_data_dir/build` 顺序解析路径并用探针字校验。
- **空格键标签随方案变化**：拼音文显示「拼音文」，苏沪混合腔显示「混合腔」。
- **键盘配列选项**：默认「推荐布局」（`?123`、地球键、`'`、空格、逗号、句号、回车），可切换「小企鹅默认布局」（四语适配）。
- **拼音文智能辅助、独立 `U+0027` 小撇键、候选净化、实时静默部署、恢复出厂设定与启动自动检测更新**。

## 安装（未签名 IPA，需自签）
- Sideloadly / AltStore / SideStore / 爱思助手 任选其一，用个人 Apple ID 自签安装（免费账号 7 天有效期）
- 首次使用：**先打开 App 完成首次部署** → 系统设置添加「小鸢吴语键盘」→ 输入
