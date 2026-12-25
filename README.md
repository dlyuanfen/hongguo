# 红果 Gnoix 插件

红果短剧的 Gnoix 插件版，当前版本 **1.2.4**，基于上游
[OOIUa/hongguo-ios](https://github.com/OOIUa/hongguo-ios)
（commit `d43e4ed`，v0.2.3-beta.1 之后：v5 播放接口空包修复、
下一集渐进预加载、首页三频道预加载，GPL-3.0-only）。
插件名仍叫红果，不跟上游改名。

下载 `hongguo.gnoixplugin` 导入 Gnoix 即可。更新在 Gnoix 插件管理里
完成（manifest 的 updateURL 指向本仓库 raw `update.json`），
不走上游全能签/IPA 通道。

同一 Release 另有独立版 `hongguo.ipa`（bundle
`com.dlyuanfen.hongguo`，与插件同版本同 UI、小房子导航保留，
无签名需自行签名安装；数据在 App 自己沙盒，与插件互不相通）。
IPA 更新通道为本仓库 raw `update-ipa.json`。

## 1.2.4 是什么

修上游原有故障：正常播下一集常出现「此视频暂时无法播放」，
要手动点重试 2–3 次才出来。1.2.4 改为播放失败自动重试
（重新获取播放地址，0.5/1/2/3/5 秒退避共 5 次，重试期间显示
加载不弹错误页，全部失败才显示手动重试）；看当前集时预缓冲
下一集失败也自动重试预取，切集直接播。未经手机验证。

## 与上游的差异（只改这些，其余原样）

- **底栏小房子导航**：底部导航整条取消。首页沉浸流里继续播放框
  向左缩短，右侧同排一个小房子胶囊，两胶囊等高齐平、间隔约 1mm；
  点小房子向上弹出首页 / 发现 / 片单 / 我的（带轻震动）。
  首页右侧收藏 / 评论 / 选集整列去掉，由小房子替代。
  其他 tab 根页小房子贴右下角；详情等二级页面不显示；
  播放页原样不动，小房子被播放页盖住，返回主页再出现。
- **插件化基础设施**：数据目录/缓存重定向到宿主给的插件目录
  （上游 `Hongguo/…` 子目录整体落进去），偏好走独立
  UserDefaults suite，协议签名 JS 与品牌资产从插件 framework 读取，
  版本号读 framework Info.plist。
- **更新源**：应用内更新禁用上游通道，改由 Gnoix 检查；
  「关于软件」入口与页面已去掉；上游出处与 GPL-3.0-only 许可
  见本 README 与随包 Licenses。

## 结构

三个仓库平级：`Hongguo`（上游，apply 补丁后）、`Gnoix`
（PluginKit）、本仓库。补丁链显式有序：

1. `patches/Hongguo/PluginPaths.patch` — 路径/偏好/资源隔离 + 插件桥
2. `patches/Hongguo/BottomNav.patch` — 小房子底栏
3. `patches/Hongguo/UpdateSource.patch` — 更新源禁用 + 去掉关于软件
   + 编译修复 + 播放线路（自动换线/备用域名导入/诊断）
4. `patches/Hongguo/PlaybackRetry.patch` — 播放失败自动重试 +
   下一集预缓冲失败自动重试（1.2.4）

构建走 GitHub Actions（macOS runner，Xcode 27.2）：
checkout 上游固定 commit → apply 四段补丁 → XcodeGen 生成工程 →
编 `HongguoPlugin.framework` → 打包 `hongguo.gnoixplugin`
（`scripts/package-plugin.sh`，内含校验断言）。

## 许可

GPL-3.0-only，与上游一致。`LICENSE` 为上游许可原文，
framework 内随包带 `Licenses/`（GPL-3.0、ThirdPartyNotices、
hongguo-web-MIT）。本仓库的补丁与脚手架代码同样以 GPL-3.0-only 发布。
