# Pre-Build Plan Review: Floating Holographic Io Globe

**Reviewed:** 2026-11-27 | **Reviewer:** Gemini Neon (read-only) | **Repo:** `E:\Work\AI\war-idols` (`master`)
**Evidence tags:** `[seen]` = verified in live files/commands/web search; `[inferred]` = technical deduction from verified specs.

---

## 1. Repo feasibility
- **Engine & renderer:** Godot **4.7.2.stable**, **Forward Plus**, `960×540` with `canvas_items` stretch (`[seen]` `game/project.godot:16,25-27`, `Godot_v4.7.2-stable_win64_console.exe --version`).
- **Web export renderer:** Web builds automatically run **Compatibility (WebGL 2 / OpenGL ES 3)** with threads off (`variant/thread_support=false`) and desktop VRAM compression only (`[seen]` `docs/demo_spec.md:36-42`, `game/export_presets.cfg:4,27-29`). Only `demo_tunnel` is exported today; `tools/export_demo.ps1:74` bans `hub/` and `main/main.*` from demo packs, so testing the globe on web will need a dedicated test preset or full-game web preset.
- **Vertex displacement in WebGL 2:** Supported (`MAX_VERTEX_TEXTURE_IMAGE_UNITS >= 16` in GLES 3 / WebGL 2) (`[inferred]`). Use `textureLod(height_tex, uv, 0.0)` with `filter_linear` (no mipmaps in vertex stage) to avoid driver quirks.
- **`fwidth()` / derivatives in WebGL 2:** Native in WebGL 2 fragment shaders (`[inferred]`). Keep `fwidth()` outside divergent branches, and guard longitude gridlines against the UV seam jump (`uv.x` wrapping `1.0 -> 0.0`) by taking `min(fwidth(u), fwidth(fract(u + 0.5)))`.
- **3D over a 2D hub — use `SubViewport`, not a bare 3D layer:** `Main/World` is a `Node` (`[seen]` `game/main/main.tscn:18`) and `Hub` is a `Control` (`[seen]` `game/hub/hub.tscn:5`). A raw `Node3D` renders *behind* `Control` nodes, so a 2D painted hub `TextureRect` would occlude it unless pushed to a negative `CanvasLayer`. Embedding a `SubViewportContainer` + `SubViewport` (`transparent_bg = true`, `own_world_3d = true`) inside `Hub` keeps `Hub` self-contained and preserves `Main`'s contract.
- **WebGL 2 `SubViewport` traps to verify in Stage 1 (`[inferred]`):** (1) transparent `SubViewport` outputs **premultiplied alpha**—use a premult-alpha blend or un-premultiply (`COLOR.rgb /= max(COLOR.a, 0.0001)`) so holographic edges don't darken; (2) do **not** attach a Sky `WorldEnvironment` inside the SubViewport or Compatibility breaks transparency; (3) disable SubViewport MSAA on WebGL 2 (test locally via `--rendering-method gl_compatibility`, as `docs/demo_spec.md:38` did).

## 2. Existing code to reuse
- **Hub contract (`[seen]` `game/hub/hub.gd:1-9,49,111-120`, `game/main/main.gd:181-188`):** `Hub` already hides its entire layout behind `setup(offers)` and three signals (`segment_chosen`, `menu_requested`, `dossiers_requested`). The globe and theatre view can live inside `game/hub/` without touching `Main`. Watch out for `game/tests/first_shot_campaign.gd:220-232`, which directly clicks `Hub/Missions` and `Panel/Column/Body/<id>`.
- **Sharp `SubViewport` sizing (`[seen]` `game/minigames/tunnel/tunnel_segment.gd:104-115`):** `_fit()` sizes a `SubViewportContainer` to native window pixels and scales it back to the `960×540` canvas so 3D/HD visuals stay crisp on 1080p+ displays. Reuse this pattern for the globe container.
- **Interruptible 3D tweening (`[seen]` `game/minigames/stealth/camera_rig.gd:56-65`):** `_switch.kill()` + `create_tween().set_parallel().set_trans(Tween.TRANS_SINE)` is the repo's cleanest template for mid-animation hover reversal and click camera swings.
- **Spatial visor/displacement shaders (`[seen]` `game/minigames/runner/ground.gdshader:29-36`, `route_lock.gdshader:1-36`):** Existing 3D vertex-displacement and unshaded holographic-style overlay idioms (`render_mode unshaded, depth_draw_never, blend_mix`, flicker, progressive `reveal_len`).
- **Sweeping wipe front (`[seen]` `game/vn_engine/stage_camo.gdshader:67-95`, `vn_stage_fx.gd:41-80`):** Noise-perturbed wipe front with a glowing edge band (`cloak * solid * 4.0`) driven by a tweened `clock` uniform instead of raw `TIME` so pause/reverse stays deterministic.
- **Transitions (`[seen]` `game/main/transition.gd:25-41`):** Main's fade-to-black swap already handles leaving the hub for a chosen segment.
- **Missing today (`[seen]` repo + `E:\Work\AI\vn-engine` scan):** No existing globe, planet, contour-line, or mission-map code exists in either repo.

## 3. Fit with repo docs
- **Briefing/hub map conflict (`[seen]` `docs/stealth_spec.md` §8 "The map", lines 371-425, and §10, lines 483-485):** Proposes one shared 2D widget (`Polygon2D`/`Line2D` lerping isometric ↔ top-down) for stealth briefings *and* "the hub's colony map". Marked `[proposed]` / unsettled; the 3D globe diverges from sharing that 2D widget (though the shader's `plane` mode could later serve 2D/top-down briefings).
- **Hub room tech (`[seen]` `STATUS.md` "Threads" line 55; `docs/main_spec.md` §4 lines 97-101):** `STATUS.md` notes "The hub's real room (3D bunker, characters possibly 2D)", while `main_spec.md` §4 explicitly defers 3D-vs-painted inside `hub.tscn`. Painted 2D hub + 3D globe fits `main_spec.md` cleanly, just needs a `STATUS.md` update once approved.
- **Navigation depth & offers (`[seen]` `docs/game_design.md` "THE DAY" lines 96-103, 193-231, 436-437; `docs/main_spec.md:109`):** Current design is a flat offer list (runner routes with X'd-out locks, stealth jobs, interviews, Rest) and single mandatory items on scripted slots. Adding `hub -> globe -> theatre -> battlefield` adds two extra layers; keep Rest, Interviews, and scripted single-item slots fast/reachable without burying them inside empty theatres.
- **Canon & spoiler guard (`[seen]` `docs/canon/09_places.md:8-22`, `docs/stealth_spec.md:395-397`):** Canon places include Loki Patera, Chaac Patera, Juno (new capital), and **Argos (old capital — explicitly "Held back" until someone goes there)**. Do not put Argos on the idle globe early. Also note the AR-visor twist: a "violet creep" front matches pre-reveal Ministry framing, so plan how the overlay degrades/relabels post-reveal (like dossiers).
- **Palette & UI craft (`[seen]` `game/hub/hub.gd:13-16`, `AGENTS.md` "UI & presentation", `E:\Work\AI\production\craft\ui-feel.md:9-19`):** Teal (`#79ead1`) and dark violet (`#2b2740`) already anchor the hub placeholder. `ui-feel.md` requires eased interruptible transitions (matches plan) plus a **reduced-motion fallback** (`ui-feel.md:13`); note `game/ui/settings.gd` has no reduced-motion toggle yet.
- **Scope / priority (`[seen]` `STATUS.md` "Focus" line 6; `AGENTS.md` "What wins"):** Active focus is runner + stealth jam playtests; replacing the 2D table-zoom mission-map design requires Wasu's sign-off before editing design docs.

## 4. Performance
- **Bottleneck profile (`[inferred]`):** One continuously spinning holographic sphere is **cheap in geometry** even on WebGL 2, provided the shader is `unshaded` (no PBR lights/shadows/SSAO) and SubViewport fill rate is bounded. Fragment overdraw, full-screen glow, and MSAA are the real low-end / WebGL 2 risks.
- **Recommended sphere subdivision (`[inferred]`):**
  - **`SphereMesh` at `radial_segments = 96, rings = 48`** (~9,216 tris / ~4,700 verts), or a **subdivided cube-sphere / icosphere (~8k–10k tris)** if pole pinching hurts `fwidth` contours or displacement.
  - Lower (64×32, ~4k tris) looks noticeably faceted when zoomed full-screen; higher (128×64+, ~16k+ tris) wastes vertex shading for minimal visual gain at `960×540`–`1080p`.
  - Coherent idle short-circuit: `if (morph > 0.001)` in `vertex()` skips the height texture fetch entirely while idling over the hub.
- **Recommended texture sizes (`[inferred]`):**
  - **Io albedo:** **1024×512** for web/idle (~0.5 MB VRAM compressed), max **2048×1024** (~2 MB compressed; one hemisphere covers at most ~1024 px wide on 1080p). Skip 4K to protect web download size.
  - **Height map:** **1024×512, 16-bit grayscale PNG (`R16`, ~1 MB)**—8-bit height maps produce ugly stair-stepped rings under `fract/fwidth` contour extraction.
  - **Faction mask:** **512×256 RGBA8** (~128 KB; R = Ministry, G = creep, B = front pulse/hotspots).
- **SubViewport sizing (`[inferred]`):** At idle, size the `SubViewport` tightly around the table globe (~320×320–400×400 px, not full 1080p) and expand only on click; skip SubViewport MSAA and rely on `fwidth` line AA + Fresnel edge fade.

## 5. Io data
- **NASA/USGS Io Albedo Maps (`[seen]` via web search):**
  - **USGS Io Galileo SSI / Voyager Color Merged Global Mosaic (1 km):** Native ~1 km/px (`11,445 × 5,723` Simple Cylindrical / equirectangular `.tif`), **Public Domain** (U.S. federal work; credit NASA/JPL/USGS). Landing page: `https://astrogeology.usgs.gov/search/map/io_galileo_ssi_voyager_color_merged_global_mosaic_1km` (mosaic server: `https://planetarymaps.usgs.gov/mosaic/Io_GalileoSSI-Voyager_Global_Mosaic_ClrMerge_1km.tif`). A 1 km grayscale global mosaic is also on USGS Astropedia.
  - **Solar System Scope / NASA SVS / JPL Photojournal:** Solar System Scope provides pre-sized 2K equirectangular Io textures under **CC BY 4.0** (attribution required). NASA SVS and JPL Photojournal imagery are **Public Domain** (credit NASA/JPL-Caltech). The raw USGS 1 km mosaic downsampled to 2048×1024 is the cleanest choice (no license obligations, authentic feature placement).
- **Does a real global Io DEM exist? (`[seen]` via web search):**
  - **No complete, high-resolution global DEM exists.** Io has no laser-altimeter orbiter; polar and stereo coverage have large gaps.
  - The best real dataset is **White, Schenk, Nimmo & Hoogenboom (2014)** (*JGR Planets*, DOI `10.1002/2013JE004591`), a stereo + limb-profile DTM covering **~75% of Io** with uneven resolution and seam gaps—published as a research paper product (with some community derivatives on GitHub/USRA), not a clean turnkey PDS global DEM.
- **Recommendation — Hybrid height map (`[inferred]`):** Use the **real USGS 1 km albedo** for the holographic surface, paired with a **hybrid 16-bit height map**: derive subtle caldera depressions from blurred dark paterae in the USGS mosaic (Loki, Chaac), hand-stamp Io's real tall mountains (Boösaule Montes ~17 km, Haemus Mons, Ionian Mons) plus War Idol landmarks (Juno), and blend smooth multi-octave procedural relief so contour lines read crisply everywhere with zero missing-data holes.

## 6. Open source
- **Surface contour lines** (`xtarsia`, GodotShaders) — **CC0 (Public Domain)** — `https://godotshaders.com/shader/surface-contour-lines/` (`[seen]` via web search).
  - *Take:* The `fract`/`fwidth` screen-space anti-aliased contour line math and depth-based fractal interval fading so contours stay clean from table-idle size up to full-screen zoom.
- **3D Hologram Shader** (`Loop_Box`, GodotShaders) — **CC0 (Public Domain)** — `https://godotshaders.com/shader/3d-hologram-shader/` (`[seen]` via web search).
  - *Take:* Fresnel rim-glow, scanline modulation, and optional light glitch jitter for the unshaded spatial hologram base.
- **Advance-hologram-shader-AAA** (`AnnieIsthar`, GitHub) — **MIT** — `https://github.com/AnnieIsthar/Advance-hologram-shader-AAA` (`[seen]` via web search).
  - *Take:* Clean Godot 4 spatial hologram uniform organization and soft tint + Fresnel highlight blending reference.
- **ProceduralPlanetGodot** (`athillion`, GitHub) — **MIT** — `https://github.com/athillion/ProceduralPlanetGodot` (`[seen]` via web search).
  - *Take:* Optional cube-sphere mesh generator if Godot's built-in `SphereMesh` shows distracting UV pinching at the poles under displacement/contours.
- *Takeaway (`[inferred]`):* None combines `sphere/plane` mode + sweeping wipe + faction mask; write one focused custom `.gdshader` (~120–160 lines) borrowing the CC0 `fwidth` contour math, Fresnel/scanline formulas, and `stage_camo.gdshader`'s sweep-front trick.

---

## Stage recommendations
- **Stage 1 (Idle globe over hub, web-ready):** **GO (with change)** — build inside `Hub` via a tight transparent `SubViewport` (`own_world_3d`, unshaded, no MSAA, no Sky) and prove frame rate + alpha compositing in `--rendering-method gl_compatibility` and a real WebGL 2 export before starting Stage 2.
- **Stage 2 (Hover morph + contour/grid/wipe & interruptible reverse):** **GO** — build the self-contained `sphere/plane` spatial shader on a 16-bit 1024×512 hybrid height map (`textureLod` in vertex, seam-safe `fwidth` in fragment), interruptible tween (`camera_rig.gd` pattern), and a reduced-motion fallback.
- **Stage 3 (War front overlay):** **CHANGE** — wire the optional 512×256 faction-mask uniform into the Stage 2 shader now (nearly free), but defer final mask art/markers until Wasu settles what the front reveals pre/post-visor-twist and keeps Argos hidden.
- **Stage 4 (Click swing to full-screen map + placeholder theatre view):** **CHANGE / HOLD for UX sign-off** — get Wasu's explicit OK to replace the 2D table-zoom design and settle how non-map offers (Rest, Interviews, scripted single-item slots) stay 1-click accessible (and how `first_shot_campaign.gd` tests the hub) before wiring the 4-level flow.

---

## What I did
- **Files read:** `CLAUDE.md`, `STATUS.md`, `game/project.godot`, `game/export_presets.cfg`, `game/main/main.tscn`, `game/main/main.gd`, `game/main/transition.gd`, `game/hub/hub.tscn`, `game/hub/hub.gd`, `game/minigames/runner/ground.gdshader`, `game/minigames/runner/route_lock.gdshader`, `game/minigames/runner/runner_segment.gd`, `game/minigames/runner/run.tscn` (L1–120), `game/minigames/stealth/camera_rig.gd`, `game/minigames/tunnel/tunnel_segment.tscn`, `game/minigames/tunnel/tunnel_segment.gd`, `game/ui/settings.gd`, `game/vn_engine/scene_effects.gdshader`, `game/vn_engine/stage_camo.gdshader`, `game/vn_engine/stage_perspective.gdshader`, `game/vn_engine/vn_stage_fx.gd` (L1–120), `game/vn_engine/vn_config.gd` (L1–60), `game/calendar/calendar_data.gd` (L1–120), `tools/export_demo.ps1`, `docs/demo_spec.md`, `docs/main_spec.md` (L70–144), `docs/stealth_spec.md` (L360–495), `docs/game_design.md` (L80–240), `docs/canon/09_places.md`, `docs/canon/11_campaign.md`, `docs/canon/15_military.md`, `docs/runner_routes_spec.md`, `docs/story_inbox.md`, `E:\Work\AI\production\craft\ui-feel.md`.
- **Files written:** `reports/2026-11-27-neon-holo-globe-check.md` (created `reports/`; no existing reports folder existed in the repo).
- **Commands run:** `git status -sb`, directory listings (`root`, `docs/`, `game/`, `E:\Work\AI\vn-engine`), `Select-String` scans across `game/` shaders/3D/tweens/tests and `docs/`, and `Godot_v4.7.2-stable_win64_console.exe --version`.
- **Web searches run:** USGS Astrogeology Io global mosaic albedo & pixel resolution, USGS/White & Schenk (2014) Io DEM/topography, Solar System Scope / NASA SVS / JPL licensing, Godot 4 WebGL2/Compatibility `SubViewport` + `transparent_bg` + `fwidth`/vertex texture behavior, Godot 4 open-source contour/hologram/planet shaders and licenses.
- **Skipped / unreadable:** `docs/war_idols_design_doc.docx` (binary Word doc; live `.md` docs cover current design), `claude/decisions.md` (external Claude Project doc, not in repo), and `sandbox/` / `_archive/` (frozen/superseded per `CLAUDE.md` & `AGENTS.md`). No tests were run (read-only plan review).
