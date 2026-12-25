# 红果 Gnoix 插件

红果短剧的 Gnoix 插件版，当前版本 **1.2.6**，基于上游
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

## 1.2.6 更新内容

- **应用图标更新**：更换为 3D 软陶风格新图标，插件与独立 IPA
  同步生效，应用内品牌标识一并更新。
- **小窗与后台播放解耦**：仅开启「小窗播放」即可在切换应用时
  自动进入画中画，不再需要同时开启「后台播放」；开启小窗时
  自动激活播放音频会话并保持视频层挂载。「后台播放」保持
  独立的息屏听剧模式，两者互不依赖；小窗未成功进入时才
  回退至后台听剧或暂停。
- **返回应用自动恢复**：返回应用时主动退出画中画并恢复至
  原播放器继续播放，清除「正在小窗播放」占位，无需手动
  将小窗缩回播放器。
- 插件版受 Gnoix 宿主后台与画中画能力限制，实际效果以宿主
  支持为准；独立 IPA 版完整生效。
- 未经真机验证。

## 1.2.5 更新内容

- **小窗播放改为自动模式**：「小窗播放」调整为开关状态，开启后
  不立即弹出；切换至其他应用或返回桌面时自动进入画中画，
  返回应用时自动恢复至原播放器继续播放。
- **反复生效**：画中画控制器在每次退出后保留并重新就绪，
  多次进出后台均可自动进入小窗，不再仅首次生效。
- **恢复占位清除**：返回应用时立即清除「正在小窗播放」占位，
  画面直接回到原播放器。
- 关闭开关后不再自动进入小窗；设置中的「离开应用时自动进入
  画中画」与播放页开关为同一状态。
- 插件版受 Gnoix 宿主后台与画中画能力限制，实际效果以宿主
  支持为准；独立 IPA 版完整生效。
- 未经真机验证。

## 1.2.4 更新内容

- 播放失败自动重试：重新获取播放地址并重建播放项，
  按 0.5/1/2/3/5 秒退避重试共 5 次，重试期间显示加载状态、
  不显示错误页，全部失败后保留手动重试入口。
- 下一集预缓冲失败自动重试预取，切集播放更流畅。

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
5. `patches/Hongguo/PictureInPicture.patch` — 小窗播放自动模式：
   开关化、切后台自动进入、返回自动恢复、与后台播放解耦（1.2.5–1.2.6）

构建走 GitHub Actions（macOS runner，Xcode 27.2）：
checkout 上游固定 commit → apply 五段补丁 → XcodeGen 生成工程 →
编 `HongguoPlugin.framework` → 打包 `hongguo.gnoixplugin`
（`scripts/package-plugin.sh`，内含校验断言）。

## 许可

GPL-3.0-only，与上游一致。`LICENSE` 为上游许可原文，
framework 内随包带 `Licenses/`（GPL-3.0、ThirdPartyNotices、
hongguo-web-MIT）。本仓库的补丁与脚手架代码同样以 GPL-3.0-only 发布。
