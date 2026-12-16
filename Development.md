# Beyond the Melody · A little light

**Second Windows edition · 17 December 2026**

This episode follows one evening. Honeycomb knows how to use a notch Lyra carved in a spoon. Stitch remembers the bridge lamp. Recognition fades while the work remains. The last musical choice leaves room for either Lyra’s name or an answering whistle. The three decisions change exchanges, memories and sound cues before converging at the cottage.

## Art review

1. **The cast.** The supplied full-body and portrait sheets guided the proportions, ear angles, eyes, cloth and mane. Six individually painted expressions and six residents replace the old cutouts. Godot binds textured meshes to Skeleton2D chains with separately weighted limbs, cloth, hair, ears and forehooves. Review of moving frames caught a cuff on the wrong leg, a rigid step, a wobbling instrument, washed-out eyes in frost and breath starting too far from the nose. Revised weights, registration, rim lighting and contact positions were checked at street size and in close-up.
2. **The book and the street.** Four buildings hinge up independently on a meadow, followed by a wash into the valley. The clock tower, Golden Oak, Sugarcube Corner and Carousel Boutique have separate contact shadows. The red barn is on the left hill. An animated window, a pressed tulip and a low candle mark elapsed time. A parcel tag carries the failed signature. Paper fibres break up the ink glyph by glyph. The lamps and skinned reflections were checked against the paving, and the boundary stance was lifted onto the lip of the bridge.
3. **The performance.** The camera holds the speakers together and leaves the captions at a fixed scale. A review from both sides of the bakery led to wider spacing between the faces. A captured bridge performance led to a quieter rain and crowd mix. Each string has three recordings synthesized for the score. Four dry and four wet footfalls follow planted hooves. The accompaniment recedes over the second view of the cottage. The name erodes before the closing line.

The frame gallery contains 63 actor images and 24 story frames. The street, full figure and portrait views are renders of the same held pose at different camera scales. Native crops show the pixels of the original wide frame. The 77-second film is a timed excerpt from the bridge encounter through the first dream. It contains spoilers. The game itself waits for input.

## Reproducible checks

Godot 4.7.2 on Windows with the Mobile Vulkan renderer. Run from this folder with a Godot console executable on PATH. Create the proof directory before using the capture switches.

```powershell
New-Item -ItemType Directory -Force -Path proof
godot --headless --path game --import
godot --headless --path game -- --check
godot --headless --path game --fixed-fps 24 -- --rehearse --reading
godot --headless --path game --fixed-fps 24 -- --rehearse --reading --alternate
godot --path game --resolution 1920x1080 --fixed-fps 60 -- --portraits --steps
godot --path game --resolution 1920x1080 --fixed-fps 60 -- --capture --scenes=desk,tulip,page,turn,fold,popup,opening,vista,baker,written,blank,repair,mist,shelter,plucked,dream,veil,answer,invitation,coda,home,signed,end,dissolved
python source/review.py
```

| Verification | Result |
| --- | --- |
| Automated checks | 27 passed, including return-point recovery, lost recognition, late replay during the final note, pointer and controller input, wet steps and the final silence |
| Direct route, choosing the second response | 16 min 00 s, 2,092 words, 109 dialogue and narration lines, 25 played notes |
| Four desk studies, choosing the first response | 16 min 57 s, 2,235 words, 117 dialogue and narration lines, 25 played notes |
| Windows High, 1920 × 1080 | 376.0 mean FPS, 3.16 ms at p95 and 4.70 ms at p99 |
| Windows Low, 1920 × 1080 | 742.8 mean FPS, 1.89 ms at p95 and 2.32 ms at p99 |

The durations use simulated input at 190 words per minute, one advance per line, deliberate choices and listening to all five demonstrations. A fast reader can finish sooner. The benchmark moves through rain for 720 measured frames per preset, after a warm-up, with VSync off on one NVIDIA GeForce RTX 5060 Laptop GPU. These are measurements of that scene and machine. The controller checks inject button events. A physical controller and other GPU families remain unverified.

The English edition is complete for this episode. Simplified Chinese is a partial overlay. The cast uses articulated digital paintings, including discrete changes of expression. The village and memory sequences use layered 2.5D illustration. The Windows executable is unsigned. The release contains no editor-only rehearsal or portrait scripts.

## Rebuild

Create a release folder. Run Godot with `--headless --path game --script ../source/notices.gd`, then `--headless --path game --export-release "Windows Desktop" "../release/Beyond the Melody.exe"` using matching export templates. Put the player guide beside the executable. Run `python source/package.py` to create the Windows and source archives and check each ZIP’s integrity. The frame gallery is a separate download.

