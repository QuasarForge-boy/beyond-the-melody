# Beyond the Melody

<sub>《旋律之后》· Interactive Visual Journal &amp; Lyre Anthology</sub>

> *“我叫莱拉·心弦，而你不会记住我。”*  
> *“My name is Lyra Heartstrings, and you will not remember me.”*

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

- **Full Bilingual Support (`EN` / `简体中文`) with Live Switching** — 130 synchronized catalogue entries; press **`F2`** (or switch from the desk / pause menu) anytime, even mid-dialogue, without losing your place.
- **Articulated Painterly Cast & Living 2.5D Book** — 6 hand-painted Lyra expressions + 6 Ponyville residents bound to Godot `Skeleton2D` rigs with dynamic rim lighting, wet-ground reflections, a 4-landmark unfolding pop-up journal, and glyph-by-glyph dissolving ink shaders.
- **8 Original Synthesized Melodies & Free Lyre Mode** — Complete interactive **Folio / 手抄乐谱集** and **Soundtrack Room / 原声聆听室** with synchronized visual score playback, plus an 8-string **Free Lyre / 自由弹奏** mode (`1–8` or `A–K`) at both the cottage desk and rain-lit bridge.
- **6 Keepsakes, Secret Letter & Memory Gallery** — Explore hidden fandom Easter eggs across Ponyville to unseal Lyra's hidden letter to the reader, revisit chapters without touching your story bookmark, and track all branching choices.
- **Cottage Ambience Mode / 听雨伴读** — Relax with rain on glass, candle flicker, and gentle rotating lyre accompaniment.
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
| Folio / Keepsakes / Gallery / 快捷页 | `M` / `K` / `G` (`L` Free Lyre) | — |
| Pause, Bookmark & Settings / 菜单与书签 | `Esc` (`F5` save · `F9` load · `F11` fullscreen) | `Start` / `B` |

Saves and collector progress are stored locally under `%APPDATA%\Beyond the Melody`.

---

## Run from Source & Verify / 源码运行与自动化测试

Requires **Godot 4.7.2** (Mobile Vulkan renderer, zero C# dependencies).

```powershell
# 1. Import resources
godot --headless --path game --import

# 2. Run the full 75-assertion automated test suite (base + collector's edition)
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
- `Development.md` — Engineering, art review, and benchmark notes.
- `SHA256-v2.txt` — SHA-256 verification checksums for release packages.

---

## Credits & Disclaimer / 致谢与同人声明

- Inspired by ***Background Pony*** by **shortskirtsandexplosions**, and dedicated to the *My Little Pony* fandom.
- Story text and synthesized music are original to this fan work; digital paintings are AI-assisted and adapted from character reference sheets; animated and assembled with Godot Engine and Blender.
- This is a free, non-commercial, independent fan work unaffiliated with Hasbro or the original fanfic author.

> *“让世界变得更美，哪怕世界不会记得是谁让它变得更美。”*
