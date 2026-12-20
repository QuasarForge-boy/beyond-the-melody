# 《背景小马：旋律之后》电子资产大补齐与 v3.5.0 接入总架构蓝图

> **状态**：**Batch 1（10 张）+ Batch 2（7 张）共 17 张核心电子资产已于 2026-12-20 全部通过用户终审！**  
> **当前游戏稳定基线**：`v3.4.0`（提交 `2613b98`，全主线 `6 / 6` 完结，1,531/1,531 断言全绿，`game/` 零改动）  
> **工程原则**：**严禁随意改动既定剧情文本与核心设定**；仅以过审的高精度电子资产、正式 Skeleton2D 骨骼绑定与原著考据动作全面升级全五幕视觉演绎。

---

## 一、已全部过审的 17 张电子资产清册（双备份位置）

- **工程暂存原件**：`proof/assets_v35/candidates/`（位于 `.gitignore` 审图区）
- **正式入库目录**：`game/art/cast_canon/`、`game/art/props/`、`game/art/act4/`、`game/art/act5/`
- **三张高清总览审图**：
  - `01_Batch2_M6全员与正统无序_同框审图.png`
  - `02_Batch1_阿丽娅吹笛_瘦弱彗星_花岗岩曳步_同框审图.png`
  - `03_Batch1_写实水彩二十朵郁金香_四阶段审图.png`

### Batch 1 · 五大痛点重塑资产（起源线程 `01a27fb5` 原装水彩，10 张）
| 文件名 | 尺寸 | 锚点 / 规格说明 | 目标接入位置（绝不改剧情） |
| --- | --- | --- | --- |
| `aria_stand.png` | `1440×940` RGBA | 尖锐扫背暗影骨饰、镂空肋骨、锐利残翼、星云雾鬃、惨白眼眸，与 `aria_flute.png` 共享蹄底锚点 | 替换 `game/art/act4/aria.png`，用于第四幕深渊对峙 & 第五幕王座厅对话，配正式 Skeleton2D 骨骼 |
| `aria_flute.png` | `1440×940` RGBA | 同角色闭目低首，**吹奏悬浮于紫蓝魔力流光中的皎洁银长笛**（忠实 Ch. 19 原文 p97–99） | 第五幕 Scene 3《孤寂的二重奏》合奏专属动作姿态（彻底告别站桩看着！） |
| `granite_shuffle.png` | `790×900` RGBA | 清瘦沧桑、花白山羊胡、补丁旧针织背心的建镇元老 | 替换第三幕 Scene 2《石之音》里复用镇民大叔 `alder.png` 的画面，配基础骨骼呼吸 |
| `comet_sleep.png` | `480×420` RGBA | 瘦弱淡橘流浪小猫蜷睡在细长橘爪上（蹄底 `y≈381`） | 替换 `comet_cat.gd` 纯矢量胖橘球，全局用于伴读木屋、自由弹奏、第三幕与终章 |
| `comet_alert.png` | `480×420` RGBA | 瘦弱淡橘小猫坐姿抬眼，明亮琥珀双瞳（一瞬忘却态） | `comet_cat.gd` 唤醒/忘却态 + 第三幕 Scene 4 收养互动 |
| `comet_nuzzle.png` | `480×420` RGBA | 瘦弱淡橘小猫眯眼翘尾弓背亲昵蹭鼻态 | `comet_cat.gd` 抚摸呼噜态 + 第五幕终章壁炉陪伴 |
| `tulips_01.png` | `960×960` RGBA | 窑变青绿釉瓷瓶（612–959 行 4 态逐像素对齐），精确 1 朵带露写实金色郁金香 | 第二幕 Scene 3 第 1 个清晨（替换廉价代码贴片花束） |
| `tulips_07.png` | `960×960` RGBA | 同瓶逐像素对齐，精确 7 朵自然错落金色郁金香 | 第二幕 Scene 3 第 7 个清晨 |
| `tulips_14.png` | `960×960` RGBA | 同瓶逐像素对齐，精确 14 朵金色郁金香 | 第二幕 Scene 3 第 14 个清晨 |
| `tulips_20.png` | `960×960` RGBA | 同瓶逐像素对齐，精确 20 朵丰盈绽放金色郁金香 | 第二幕 Scene 3 第 20 个清晨（无缝交叉淡入零抖动） |

### Batch 2 · Mane Six 全员 + 正统无序（统一水彩绘本画风，7 张）
| 文件名 | 尺寸 | 考据与风格要点 | 目标接入位置（全五幕真正演活！） |
| --- | --- | --- | --- |
| `discord_canon.png` | `680×960` RGBA | 正统鹿角羊角+红燕尾服+歪墨镜+复古无插电银麦克风+羊蹄绿龙爪 | 替换 `game/art/act4/discord.png`（彻底换掉孔雀面具司仪），调和雨夜光影并接入骨骼 |
| `applejack.png` | `697×880` RGBA | 牛仔帽、雀斑、红皮筋金马尾、三红苹果 | 第一幕《风雪与壁炉》Ch. 3 暴雪救赎与香甜苹果园壁炉登场 |
| `rarity.png` | `784×860` RGBA | 雪白毛皮（深底反抠零白边）、紫卷鬃、三蓝钻 | 第一幕《风雪与壁炉》Ch. 5 旋转木马精品屋音石附魔与红毛衣登场 |
| `twilight.png` | `744×860` RGBA | **严格 S1–S2 无翼独角兽形态**、齐刘海紫红挑染、星辰标记 | 第二幕 Ch. 6/9 图书馆与空位相框、第四幕 Ch. 17 倾诉场景登场 |
| `pinkie.png` | `763×860` RGBA | 蓬松柔粉卷鬃、温柔蓝眸、三气球 | 第二幕 Ch. 10 方糖角落落幕、第五幕 Ch. 18 欢笑告别登场 |
| `fluttershy.png` | `811×860` RGBA | 淡鹅黄天马、柔粉长鬃、三蝴蝶 | 第三幕 Ch. 13 陪同收养彗星、第五幕 Ch. 18 星座熊摇篮曲登场 |
| `rainbow.png` | `782×860` RGBA | 天蓝收翼天马、水彩彩虹鬃、云朵闪电 | 第二幕 Ch. 6 边缘实验、第五幕 Ch. 18 风暴夜空并肩登场 |

---

## 二、`v3.5.0` 总装配与骨骼建模技术架构（下次额度满血后直接执行）

### 1. 统一资产目录规范（绝不覆盖既有序章锁定资产）
- 既有锁定资产（`game/art/*.png`、`game/art/cast/**`、`game/sound/**`、`game/lyre.svg`/`lyre.ico`）保持 100% 原样。
- 新增统一主线角色与道具库：
  - `game/art/cast_canon/`：存放 `applejack.png`、`rarity.png`、`twilight.png`、`pinkie.png`、`fluttershy.png`、`rainbow.png`、`granite_shuffle.png`、`comet_sleep.png`、`comet_alert.png`、`comet_nuzzle.png`；
  - `game/art/props/`：存放 `tulips_01.png`、`tulips_07.png`、`tulips_14.png`、`tulips_20.png`；
  - 更新 `game/art/act4/aria.png`（采用 `aria_stand.png`）+ 新增 `game/art/act5/aria_flute.png` + 替换 `game/art/act4/discord.png`（采用 `discord_canon.png`）。

### 2. 统一骨骼建模模块（`game/chapters/actor_rig.gd` 扩展自 `guest_rig.gd`）
- **阿丽娅公主正式骨骼模型**：基于 `Skeleton2D` + 多段呼吸/悬翼微动/星云长鬃波动与平滑切换 `aria_stand ↔ aria_flute`；在第五幕《孤寂的二重奏》演奏期间自动切至吹银长笛态，长笛伴随音符节拍泛起皎洁银光与紫金共振声波，曲终切回站姿鞠躬并浮现第十乐章基座；
- **M6 & 花岗岩 & 正统无序统一骨骼**：复用项目 `Skeleton2D` 轻量呼吸、点头、眨眼微光与场景受光着色器（`stagelight.gdshader` 暖壁炉光 / 图书馆烛光 / 埃舍尔雨夜冷光），确保绝无纸片僵硬感；
- **瘦弱小猫彗星升级（`game/comet_cat.gd`）**：改用三态高精度水彩精灵（`comet_sleep` / `comet_alert` / `comet_nuzzle`）配平滑呼吸缩放、耳尖微动与柔和跨态淡入，保留全部既有交互逻辑（`C`/点击抚摸、拨弦竖耳、第三幕与终章陪伴）与既有自动化接口零回归！

### 3. 全五幕零改剧情精准接入清单
1. **Act I (`act1_hearth`)**：接入 `applejack.png`（Scene 2 壁炉救赎）与 `rarity.png`（Scene 3 旋转木马精品屋音石）；
2. **Act II (`act2_tulips`)**：接入 `twilight.png`（Scene 1 脉流试验 & Scene 4 空位相框）、`rainbow.png`（Scene 1）、`pinkie.png`（Scene 5 方糖角落）以及 **4 阶段写实水彩郁金香静物 `tulips_01/07/14/20.png`**（Scene 3 晨露花瓶，彻底替换程序贴片）；
3. **Act III (`act3_comet`)**：Scene 2《石之音》彻底撤掉 `alder.png` 换上专属 `granite_shuffle.png`；Scene 4 收养彗星接入 `fluttershy.png` 与全新瘦弱三态彗星；
4. **Act IV (`act4_discord`)**：Scene 1 升级为重塑骨翼阿丽娅 `aria_stand.png`（正式骨骼）；Scene 3 换上过审的正统红燕尾服墨镜 `discord_canon.png`（配雨夜光影融合）；Scene 4 倾诉场景接入 `twilight.png`；
5. **Act V (`act5_finale`)**：Scene 2 风暴夜空接入 `fluttershy.png`、`rainbow.png` 与 `pinkie.png`；Scene 3《孤寂的二重奏》实装**阿丽娅吹奏皎洁银长笛 `aria_flute.png` 正式骨骼合奏**；Scene 5 终章壁炉同步启用瘦弱水彩小猫彗星！

### 4. Batch 3 · 剩余原著配角规划（待后续额度开启）
- 晨露（Morning Dew）、月亮舞（Moondancer）、斯派克（Spike）、露娜公主、塞拉斯蒂娅公主、飞板璐（Scootaloo）、焦糖仔（Caramel）、四位音乐家（奥克塔维娅/梅洛蒂娅/J.R. 巴德/维尼尔·斯酷奇）。
- 待全部资产就绪后再评估：终极全五幕 1080p 宣传 PV + Blender/Godot 3D 小马镇大世界。
