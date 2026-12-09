# EVA · 六档座舱

绫波零的培养舱、明日香的橙红色雷达、初号机脚下的裂痕，都随实车档位出现。EVA 是为 NinebotDash 绘制的社区仪表主题，主题 ID 为 `eva`。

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

## 获取主题

[下载 EVA 1.0.2 主题包](https://github.com/SilenceXSJ/NinebotDash-Theme-EVA/releases/download/v1.0.2/EVA-1.0.2.zip)。压缩包根目录包含 `theme.json`、`EVATheme.swift`、预览图和 18 张透明 PNG 分层。包内 ID 为 `eva`，官方索引规则对应的安装标识为 `hot.silencexsj.eva`。

这个独立仓库使用 NinebotDash 的社区主题格式。应用内「主题市场」从官方索引获取主题列表。[官方社区主题索引](https://github.com/zyfzsi/NinebotDash-Themes)

角色矢量母稿保存在 `artwork/`。修改母稿后，运行 `uv run scripts/render_assets.py` 即可重新生成全部 PNG 分层。

## 支持作者

EVA 可以免费使用。如果你喜欢这套座舱，欢迎用支付宝请我喝杯咖啡。感谢你支持我继续打磨角色动作和切档动画。

<a href="docs/alipay.jpg"><img src="docs/alipay.jpg" width="240" alt="支付宝打赏码，点击查看原图"></a>

## 署名与许可

主题作者为 SilenceXSJ。仪表基于 Fancy（zyfzsi）开发的 NinebotDash，于 2026-12-09 改编为独立社区主题包。[NinebotDash 项目](https://github.com/zyfzsi/NinebotDash)

主题原创代码采用 GPL-3.0-only，附加条款见仓库声明。EVA 是非官方同人作品，《新世纪福音战士》的角色和相关标识归各自权利人所有。[LICENSE](LICENSE) · [NOTICE](NOTICE)
