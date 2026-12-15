# EVA · NinebotDash 主题

这个仓库提供三个可分别安装的仪表主题。想让座舱跟随实车档位变化，可以选六档版。车辆只有普通档位，或完全没有档位读数时，也能直接选初号机或贰号机。

| 主题 | 选中后的表现 | 主题目录 |
| --- | --- | --- |
| EVA · 六档座舱 | 根据车辆上报的 A、E、D、S、X1、X2 切换角色和机体。 | [themes/eva](themes/eva) |
| EVA X1 · 初号机 | 八角传送门开启，初号机踏裂地面，随后周期性抬头、张颚并释放气浪。 | [themes/eva_x1](themes/eva_x1) |
| EVA X2 · 贰号机 | 交叉斩击与碎片带出暴走贰号机，四眼与刀锋随出力和氮气点亮。 | [themes/eva_x2](themes/eva_x2) |

两个独立版在进入主题时各播放一次入场动画，画面中的 01、02 是机体编号。途中换档会继续显示同一台机体。

| X1 初号机 | X2 贰号机 |
| --- | --- |
| ![紫色初号机与脚下的裂痕](themes/eva_x1/preview.jpg) | ![红色贰号机与发光刀锋](themes/eva_x2/preview.jpg) |

## 六档座舱

绫波零的培养舱、明日香的橙红色雷达、初号机脚下的裂痕，都随实车档位出现。

![EVA 六档渲染预览，上排为 A、E、D，下排为 S、X1、X2](docs/six-gears.jpg)

| 档位 | 座舱 |
| --- | --- |
| A | 绫波零与零号机。银蓝色光圈、格纳架和光学刻尺随巡航轻轻摆动。 |
| E | 绫波零进入 LCL 培养舱。回收能量时，液柱与导管泛起翡翠色亮光。 |
| D | 红色驾驶服的明日香。双眼同步眨动，背后的蜂窝与雷达环持续扫描。 |
| S | 碇真嗣进入运动座舱。出力上升时，导轨加速，肩部锁臂向外展开。 |
| X1 | 初号机穿过八角传送门，双脚踏裂地面。左侧底板透出背景光，脚下的碎石随落脚掀起，随后初号机抬头、张颚、吐息。 |
| X2 | 贰号机以交叉斩击切入，碎片与翡翠色电弧围绕暴走机体。 |

开启氮气时，六档座舱都随客户端的 `nitroMix` 渐亮。A、E 档分别点亮绫波零的冰蓝色和青绿色发夹与胸前仪表，D 档点亮明日香的胸甲和肩甲，S 档点亮真嗣的胸部核心。X1 初号机亮起琥珀色双眼、荧绿色装甲和枪尖，X2 贰号机亮起四眼、红甲和刀锋。官方氮气全屏接管后会盖住座舱，退出时灯光随之回落。

切档动画持续 1.18 秒，跨档和降档也会进入目标档位的专属过场。P 档和缺少档位信号时使用 D 档画面。仪表会随屏幕和导航布局调整，按车辆提供的数据展示功率、车电、胎压和胎温。有天气数据时，底栏也会显示天气和气温。

九号 4.3 寸屏（480×272）上，三个主题都把天气和气温放在原车 TCS 指示灯右侧。右下角英文保持原位，以 35% 不透明度显示。D、S、X1、X2 使用较短的文字，为气温留出空间。

## 获取主题

在 NinebotDash「主题市场 → Git 导入」粘贴 `SilenceXSJ/NinebotDash-Theme-EVA`，在子主题列表中选择上表的目录。也可以直接输入带子目录的地址，例如 `SilenceXSJ/NinebotDash-Theme-EVA@main#themes/eva_x1`。安装离线包时，在「主题市场 → ZIP 包」选择对应的 `.ndtheme` 或 `.zip` 文件。

六档版继续使用 `eva` 和原市场安装标识 `hot.silencexsj.eva`。

离线包下载　[六档版 1.0.4](https://github.com/SilenceXSJ/NinebotDash-Theme-EVA/releases/download/v1.0.4/EVA-1.0.4.zip) · [X1 初号机 1.0.1](https://github.com/SilenceXSJ/NinebotDash-Theme-EVA/releases/download/v1.0.4/EVA-X1-1.0.1.zip) · [X2 贰号机 1.0.1](https://github.com/SilenceXSJ/NinebotDash-Theme-EVA/releases/download/v1.0.4/EVA-X2-1.0.1.zip)

## 维护主题

三个主题的清单和预览各自在 `themes/` 下。共用的绘制源码在 `src/EVATheme.swift.j2`，角色矢量母稿在 `artwork/`。修改母稿后先运行 `uv run scripts/render_assets.py`。修改绘制源码、清单或贴图后，运行 `uv run scripts/build_themes.py`，即可刷新各包的单文件 Swift 入口和所需贴图。

仓库根目录的 `ninebot-themes.json` 提供子主题选择，根目录的 `theme.json` 兼容六档版原有的市场登记。三个主题都以 GitHub 为主仓库、Gitee 为镜像。更新市场登记时，将 `registry/repos/` 中对应的注册文件提交到官方索引的 `repos/` 目录。[官方社区主题索引](https://github.com/zyfzsi/NinebotDash-Themes)

## 支持作者

EVA 可以免费使用。如果你喜欢这套座舱，欢迎用支付宝请我喝杯咖啡。感谢你支持我继续打磨角色动作和切档动画。

<a href="docs/alipay.jpg"><img src="docs/alipay.jpg" width="240" alt="支付宝打赏码，点击查看原图"></a>

## 署名与许可

主题作者为 SilenceXSJ。仪表基于 Fancy（zyfzsi）开发的 NinebotDash，于 2026-12-09 改编为独立社区主题包。[NinebotDash 项目](https://github.com/zyfzsi/NinebotDash)

主题原创代码采用 GPL-3.0-only，附加条款见仓库声明。EVA 是非官方同人作品，《新世纪福音战士》的角色和相关标识归各自权利人所有。[LICENSE](LICENSE) · [NOTICE](NOTICE)
