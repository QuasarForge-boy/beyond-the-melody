# Beyond the Melody

<sub>《旋律之后》· Interactive Visual Journal &amp; Lyre Anthology · v2.3.1</sub>

> *“雨落小马镇：一盏修好的桥灯、几页留给明早的墨迹，和一段停留在风里的琴声。”*<br>
> *“One rainy evening in Ponyville: a mended bridge lamp, a few pages kept for tomorrow morning, and a melody left lingering in the wind.”*

An unofficial, single-evening interactive visual journal inspired by **shortskirtsandexplosions**'s classic *My Little Pony: Friendship is Magic* fanfic ***Background Pony***. Built with **Godot 4.7.2**, articulated painterly digital illustrations, real-time shaders, and an original synthesized lyre soundtrack.

一部受 **shortskirtsandexplosions** 经典同人小说《背景小马》（*Background Pony*）启发的非营利交互式视觉日记游戏。使用 **Godot 4.7.2** 打造，融合骨骼驱动的水彩绘本美术、实时雨夜光影与水洼倒影着色器，以及完全原创合成的里拉琴原声音乐。

<p align="center">
  <img src="docs/preview/desk-zh.jpg" alt="Cottage Desk (Simplified Chinese)" width="49%" />
  <img src="docs/preview/popup-book.jpg" alt="4-Landmark Pop-Up Journal" width="49%" />
</p>
<p align="center">
  <img src="docs/preview/bridge-lyre.jpg" alt="Playing the Lyre in the Rain" width="49%" />
  <img src="docs/preview/surreal-dream.jpg" alt="Surreal Violet-Gold Lyre Sequence" width="49%" />
</p>
<p align="center">
  <img src="docs/preview/veil-climax.jpg" alt="The Answering Phrase" width="49%" />
  <img src="docs/preview/collector-features-zh.jpg" alt="Collector's Edition Features (Simplified Chinese)" width="49%" />
</p>

---

## Download & Play / 下载与游玩

Download the standalone Windows build and watch the 1080p promotional trailer from [**GitHub Releases**](https://github.com/QuasarForge-boy/beyond-the-melody/releases/latest):

从 [**GitHub Releases**](https://github.com/QuasarForge-boy/beyond-the-melody/releases/latest) 直接下载独立可玩的 Windows 发行版及 1080p 宣传 PV：

- **`Beyond-the-Melody-2-Windows.zip`** — Standalone Windows x64 build (extract and launch `Beyond the Melody.exe`, no installation or internet required).
- **`Beyond-the-Melody-Trailer.mp4`** — 58-second 1080p real-gameplay promotional trailer (H.264 + AAC stereo).
- **`SHA256-v2.txt`** — Checksums for all release deliverables.

---

## Fandom Collector's Edition Highlights / 典藏版核心特性

- **Full Bilingual Support (`EN` / `简体中文`) with Live Switching** — Press **`F2`** (or switch from the desk / pause menu) anytime, even mid-dialogue, without losing your place.
- **Articulated Painterly Cast & Living 2.5D Book** — 6 painted Lyra expressions + 6 Ponyville residents bound to Godot `Skeleton2D` rigs with dynamic rim lighting, wet-ground reflections, a 4-landmark unfolding pop-up journal, and glyph-by-glyph dissolving ink shaders.
- **Living Ponyville Town AI (`town_ai.gd`) / 智能小马生态** — Purposeful POI routines replace mechanical pacing: residents and passersby dwell naturally, seek shelter in the rain, gather near the repaired bridge lamp, react to curse-driven recognition & forgetting, and pause with faint golden notes when Lyra plays nearby.
- **Emotion–Temperature–Memory Coupling & Narrative Bible** — Warm light, kindness, and music measurably slow memory erosion while rain and frost heighten it; the Memory Gallery pairs every chapter with verbatim *Background Pony* epigraphs (`docs/NARRATIVE_BIBLE.md`), and Free Lyre play-along emits warm hearth embers or gentle bridge snow motes.
- **8 Original Synthesized Melodies & Free Lyre Mode** — Complete interactive **Folio / 手抄乐谱集** and **Soundtrack Room / 原声聆听室** with synchronized visual score playback, plus an 8-string **Free Lyre / 自由弹奏** mode (`1–8` or `A–K`) at both the cottage desk and rain-lit bridge.
- **7 Keepsakes, Secret Letter & Memory Gallery** — Explore hidden fandom Easter eggs across Ponyville to unseal Lyra's hidden letter to the reader, revisit chapters without touching your story bookmark, and track all branching choices.
- **Cottage Ambience Mode / 听雨伴读** — Listen to rain on glass, sit beside the bridge lamp or watch handwritten pages drift through a violet sky.
- **Player-Paced Storytelling** — Around 16–17 minutes per reading; dialogue never auto-advances on a timer.

---

## Controls / 操作说明

| Action / 操作 | Keyboard & Mouse / 键鼠 | Controller / 手柄 |
| --- | --- | --- |
| Walk / 行走 | `A` / `D`, Arrow keys, or click road (`Shift` to hurry) | Left stick / D-pad |
| Talk, Read, Interact / 交谈与翻页 | `Space`, `Enter`, `E`, or Left click | `A` |
| Live Language Switch / 实时切换中英 | `F2` (or desk / pause menu) | Pause menu |
| Road Journal / 旅途日记 | `J` | `Y` |
| Story Lyre (5 strings) / 剧情拨弦 | `1`–`5`, click strings (`R` replay) | D-pad + `A` (`X` replay) |
| Free Lyre (8 strings) / 自由弹奏 | `1`–`8` or `A`–`K` (`Tab` switch scene) | — |
| Play-along score / 跟奏谱 | In Free Lyre, press `Q` or click the piece badge to cycle unlocked scores and Off. Follow the gold note. | — |
| Ambience / 听雨伴读 | `Tab` 换景 / scene · `N` 下一曲 / next piece · `1–8` or `ASDFGHJK` 伴奏 / play along | — |
| Folio / Keepsakes / Gallery / 快捷页 | `M` / `K` / `G` (`L` Free Lyre) | — |
| Pause, Bookmark & Settings / 菜单与书签 | `Esc` (`F5` save · `F9` load · `F11` fullscreen) | `Start` / `B` |

In the violet dream, linger for three seconds, pluck a string, press **B** or click the page with the fish to find *Echo of the Lunar Dirge*. The Memory Gallery works too. The Reader Letter still opens with the hidden five notes, or by finishing the story and collecting any three keepsakes.

自由弹奏时，按 **Q** 或点击曲名切换跟奏谱，跟着金色音符拨弦。再切一轮即可关谱。在紫雾琴境静候三秒、拨弦、按 **B** 或轻触画着小鱼的书页，都能拾得《月之挽歌的残页》。也可从记忆回廊重访。弹出隐藏的五个音，或读完故事并集齐任意三件拾遗，即可展开给读者的信。

Saves and collector progress are stored locally under `%APPDATA%\Beyond the Melody`.

---

## Run from Source & Verify / 源码运行与自动化测试

Requires **Godot 4.7.2** (Mobile Vulkan renderer, zero C# dependencies).

```powershell
# 1. Import resources
godot --headless --path game --import

# 2. Run the full automated test suite (base + collector's edition)
godot --headless --path game -- --check

# 3. Run full-route automated rehearsals (English & Simplified Chinese)
godot --headless --path game --fixed-fps 30 -- --rehearse --story=en --choices=000
godot --headless --path game --fixed-fps 30 -- --rehearse --story=zh_CN --choices=111

# 4. Launch the game in Godot
godot --path game
```

### Repository Layout / 目录结构

- `game/` — Complete Godot 4 project (`.gd` scripts, custom `.gdshader` shaders, painted textures under `game/art/`, 57 original stereo `.ogg` audio files under `game/sound/`, and bilingual scripts under `game/story/`).
- `source/` — Asset pipelines & build utilities (`score.py` & `folio.py` audio synthesis, `Bridge lamp.blend` & `lantern.py` Blender lamp asset, `slices.gd`, `notices.gd`, `package.py`, `review.py`).
- `docs/NARRATIVE_BIBLE.md` — Complete 20-chapter *Background Pony* narrative & lore reference, including the full 10-movement *Nocturne of the Firmament* archive and adaptation guardrails.
- `Development.md` — Engineering, art review, and benchmark notes.
- `SHA256-v2.txt` — SHA-256 verification checksums for release packages.

---

## Credits & Disclaimer / 致谢与同人声明

### [Background Pony · 原作《背景小马》](https://www.fimfiction.net/story/19198/background-pony)

**shortskirtsandexplosions**

### Chinese community edition · 中文社区译本

- Translation / 译者 — PinkieSparle, Nightscream
- Advisors / 顾问 — TNBi Lulamoon, 魔法师T_T
- Cover artists / 封面绘制 — Spotlight, Ramiras
- Column cover / 专栏封面 — 矽日锶钇
- FimTale archive / 中文存档 — [FimTale](https://fimtale.com/t/2520)
- Bilibili column / 哔哩哔哩专栏 — [灵鹏马尾鸢 (cv4711879)](https://www.bilibili.com/read/cv4711879)

### Special thanks · 特别鸣谢

NightlySound, Seattle_Lite, TheBrianJ, Laichonious, Gamestop, Spotlight,
Ramiras, theworstwriter, Props, Daredevil, Warden, VivaceCapriccioso,
Ben, Samrose, RazgrizS57, Demetrius, Melodia

### Production · 制作说明

Beyond the Melody is an independent, non-commercial fan work, unaffiliated with Hasbro or the original author. The episode script and synthesized lyre score are original. The AI-assisted digital paintings were adapted from character references. The team used Godot Engine and Blender for the scenes and animation.

《背景小马：旋律之后》是独立制作的非营利同人作品，与孩之宝及原作者均无隶属或合作关系。本篇剧本与合成里拉琴配乐均为原创。数字绘画以角色参考图为蓝本，借助人工智能绘制。场景与动画使用 Godot Engine 和 Blender 制作。

> *“一盏桥灯亮到天明，合上日记之前，愿你也听见那一小段留在雨声里的弦音。”*
