# Initial release versus current Flutter windowing — capabilities

Date: 2026-11-11. This is a source-inspection comparison of user-visible capabilities, not API naming, implementation architecture, prioritization, reliability certification, or a migration plan.

## Scope and pins

- Initial release: `3263984b86a415586e3e9abdab682f417b08db24` (2026-02-23); both `floating_palette-v0.1.0` and `v0.1.0` resolve here. The release branch tip and current dirty workspace are not the baseline. [Pinned release manifest](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/pubspec.yaml#L1-L5).
- Current Flutter: main at `b98afb52407777ee1b2544b93b064335ed56e340` (commit timestamp 2026-11-11T09:32:02Z), not the stable release. Stable metadata supplied for context identifies `c197ca5199e9ee5661e865596c9c07294dfab51c` / 3.47.9; the capability findings below use main exclusively. Commit identity/time and tag resolution come from the supplied verified Git/GitHub metadata; capability citations below point to immutable source lines.
- **Maturity is distinct from capability:** Flutter's source labels these APIs experimental/internal, warns against production/pub.dev use, and enables the tool feature on main/master rather than stable. This report therefore does not describe stable production windowing. [Experimental warning](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L31-L59), [feature flag](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter_tools/lib/src/features.dart#L263-L272).
- **Platforms:** the initial package registers only a macOS plugin (Windows registration is commented). Flutter main has regular/dialog/tooltip/popup/satellite factories on macOS and Windows; Linux has regular/dialog/tooltip/popup factories, but its satellite factory throws. macOS-specific findings here are not promises of identical behavior on all desktops. [Release registration](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/pubspec.yaml#L32-L38), [macOS factories](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L88-L210), [Windows factories](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_win32.dart#L148-L247), [Linux factories](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_linux.dart#L108-L218).

## Reading the statuses

Status describes Flutter's relationship to the capability, not a score: **direct** = built-in windowing equivalent (also used for explicitly identified Flutter additions); **compose** = ordinary Flutter/Dart composition without a native plugin; **partial** = meaningful overlap with limits; **extension** = needs native/plugin code outside core windowing; **different** = different lifecycle or behavior; **not_in_release** = exclude a later feature or an unsupported/external-dependency claim from the release baseline. Native extensions are possible through platform window handles; extension does not mean impossible. [macOS handle contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231).

Every row below is based on inspected source, including native implementations. Absence claims mean absent from the inspected release/common windowing surface, not impossible in Flutter or unavailable through third-party plugins. The parent's demo on a different main revision (`ad96ed…`) reportedly confirmed content growth/shrink, shared state and close/reopen; that is supporting context only, not fresh runtime verification at either pin or testing of every release feature. No application, SDK or existing user files were modified for this report.

## Capability findings

### Windows and interaction

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Additional native windows | Creates native panels with Flutter content on macOS. | Creates regular, dialog, tooltip, popup and satellite windows. | `direct` | Equivalent ability to put Flutter content in extra OS windows; platform/type limits are stated separately. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L119-L178); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1517-L1538) |
| Transient menus and nonfocused tooltips | Menu and tooltip presets configure focus and dismissal. | Popup supports menu focus/dismissal; tooltip does not take input focus. | `direct` | Equivalent use cases, with lifecycle differences covered below; no claim of identical dismissal policy. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/config/palette_preset.dart#L26-L49); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L754-L772); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L899-L915) |
| Native parent-modal dialogs | Modal preset centers and focuses a panel; no native modal session established. | A dialog with a parent is modal; macOS presents a native sheet. | `direct` | Flutter adds genuine modality beyond the release preset. direct describes Flutter support, not release parity. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/config/palette_preset.dart#L100-L108); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L287); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L485-L496); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L449-L464) |
| Keyboard focus and text entry | Keyable panel and explicit focus path support Flutter input. | Regular/dialog activation and popup focus-node routing support keyboard input. | `direct` | Popup keyboard input routes through an active regular/dialog ancestor; cannotBecomeKey is not evidence of missing popup keys. No release IME/no-activation reliability certification. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L11-L19); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FocusService.swift#L36-L60); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1017-L1041) |
| Top-level minimize, maximize and fullscreen | Initial package exposes borderless palettes, not these top-level state controls. | Regular windows expose minimize, maximize and fullscreen operations/state. | `direct` | An additional direct Flutter capability beyond the initial release; not a claim that release fullScreenAuxiliary enters fullscreen. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L287); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L337-L357); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L402-L437) |

### Sizing and placement

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Automatic native size follows content | SizeReporter measures child and requests native resizing. | shrinkWrap with resizable:false follows content changes. | `direct` | With resizable:true Flutter sizes initially, then lets the user resize; that mode stops content tracking. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/widgets/size_reporter.dart#L104-L166); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L259-L278) |
| Explicit size, user resizing and constraints | Supports explicit resizing and borderless edge resizing with minimums. | Supports sizes, resizable windows and size constraints. | `direct` | Constraint enforcement is platform-dependent. At this pin the macOS regular/dialog factories accept but omit forwarding initial constraints; setConstraints and satellite forwarding exist. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FrameService.swift#L222-L241); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L27-L44); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L359-L381); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L88-L124); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L185-L209) |
| Absolute screen placement and global cursor anchoring | Native screen coordinates, window anchors and global cursor position. | Common controllers expose no arbitrary screen-position/global-cursor operations. | `extension` | Parent-local anchor rectangles cover in-app popups; arbitrary desktop placement/cursor lookup requires native/plugin code. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FrameService.swift#L129-L177); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L191-L213); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L933-L943); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Edge anchoring with overflow adjustment | Relative palette placement and edge/gap snapping. | Parent anchor rectangle and child/parent edge anchors with flip/slide/resize adjustment. | `partial` | Flutter directly covers parent-relative placement, not arbitrary independent sibling screen placement. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L379-L408); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L111-L149); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_positioner.dart#L11-L19); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_positioner.dart#L189-L205) |
| Follow a moving parent window | Simple snap follower attaches as a native child. | Satellite follows its parent and preserves user-adjusted relative offset. | `direct` | Equivalent one-way following capability on implemented satellite platforms; Linux satellite factory throws. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L166-L172); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1123); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_linux.dart#L208-L218) |
| Bidirectional snap relationships and drag auto-snap | Contains bidirectional binding path, proximity detection and drag-end snap. | Stock satellite follows one parent; no generic auto-snap or bidirectional group controls. | `extension` | Release source contains these paths, not proof every group/drag case works. Dart bookkeeping alone cannot generically move independent OS windows. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L132-L149); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L303-L319); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L354-L425); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1123); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |

### App composition

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Exchange data, callbacks and results | Host/palette messages and waitForResult. | Shared Dart state, callbacks and Futures around Window children. | `compose` | Same application capability can be composed in Dart; this is not a comparison of messaging formats or code generation. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_messaging.dart#L17-L40); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_messaging.dart#L48-L91); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1574-L1604) |
| Content transforms and animated borders | Content-layer rotation/scale plus Dart animated gradient borders. | Transform, animation and CustomPaint can compose equivalent content visuals. | `compose` | Content visuals do not imply moving/resizing the actual native window or changing desktop hit-test bounds. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/TransformService.swift#L110-L137); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/widgets/animated_gradient_border.dart#L63-L126); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L1599-L1648); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L847-L889) |
| Track caret in an app text field | TextCursorTracker reads RenderEditable and transforms its local caret rect. | RenderEditable caret geometry plus parent-local window anchoring. | `compose` | Coordinates inside a Flutter view can be composed in Dart; arbitrary desktop conversion is a separate native extension. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L49-L93); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L121-L135); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/editable_text.dart#L5227-L5237); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L933-L943) |

### Desktop presence and lifecycle

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Independent floating panels across apps | Floating panel does not hide on app deactivation; parent not required. | Stock satellite is parented and hides on macOS deactivation. | `different` | A regular Flutter window can be independent, but does not supply persistent floating-panel behavior; native extension can change it. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L587-L605); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L628-L639); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Interact without activating the app | Nonactivating creation and focus:false policy; explicit focus removes that style and activates app. | macOS satellites are nonactivating panels; popup keyboard activation targets a regular/dialog parent. | `partial` | Some nonactivating auxiliary interaction overlaps. Neither source proves arbitrary cross-app text input without activation; release focus explicitly activates. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L66-L105); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FocusService.swift#L42-L56); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L592-L605); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1017-L1041) |
| Hide/show while retaining native window and state | Hide orders panel out; show reuses stored panel. | No generic hide/show in common contract; destruction invalidates content. | `different` | Dart app state may survive close/recreate if held outside the window. Removing Window widget alone leaves the native window valid, and is not a hide API; retained native hide/show needs extension. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L152-L195); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1531-L1533); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Hidden warmup and first-frame reveal | warmUp creates ahead of show; reveal path coordinates resize with a fallback timer. | macOS popup/satellite reveal after first frame; no general hidden warmup/reveal control. | `partial` | First-frame protection overlaps, but not explicit retained hidden warmup. Release show also calls orderFront immediately; do not certify flash-free behavior. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L200-L240); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L75-L109); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L570-L577); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L639-L651) |

### Desktop integration

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Configurable always-on-top and relative z-order | Front/back, relative ordering and named native window levels/pinning. | Built-in child/satellite ordering; no general configurable level/z-order contract. | `extension` | Stock floating satellite behavior is narrower than arbitrary level and sibling ordering controls. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L48-L108); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L190-L243); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L602-L605); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L637-L640); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| All-Spaces pinning and fullscreen auxiliary overlay | moveToActiveSpace plus fullScreenAuxiliary; pin switches to canJoinAllSpaces. | Satellite uses auxiliary/transient/moveToActiveSpace and hides inactive; no generic all-Spaces policy. | `extension` | Do not confuse Flutter top-level fullscreen support with overlaying another app fullscreen space. OS visibility behavior is source-inspected, not runtime certified. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L265-L269); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L237-L243); [Flutter macOS native](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L599-L605); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1112); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Monitor size/DPI, workareas, origins and global cursor | Screen list includes frames, visible workareas, scale and global cursor position. | Display exposes size/DPI; no corresponding full workarea/origin/global-cursor contract. | `partial` | Basic monitor metadata overlaps; full desktop geometry and cursor query require native extension. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L38-L61); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L191-L213); [Flutter Display](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/lib/ui/window.dart#L9-L39); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Inspect the active other application window | Reads frontmost app and on-screen CGWindow bounds. | No common API for enumerating another application windows. | `extension` | Release returns a matching frontmost-app window, not an accessibility selection rectangle or a general cross-app control system. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L216-L249); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |

### Input and dismissal

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Whole-window click-through to other apps | setPassthrough toggles NSWindow.ignoresMouseEvents. | No generic OS-window click-through setting. | `extension` | Flutter widget hit testing does not itself pass pointer events through the OS window to other applications. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L525-L538); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Selective OS click-through regions | Only whole-panel passthrough established; no region-based native hit testing found. | No generic selective OS hit-test regions. | `not_in_release` | Do not credit either side with selective desktop pass-through merely because transparent pixels or IgnorePointer exist; native extension required. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L525-L538); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L54-L75); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Outside-click dismissal across other apps | Local and global mouse monitors report outside clicks. | Popup has focus-loss dismissal; no common global outside-click monitor. | `partial` | Transient dismissal overlaps; global pointer coordinates, events and arbitrary panel dismiss scopes require native extension. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L281-L344); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L899-L915); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| App-local dismiss coordination and exclusive groups | Per-palette dismiss callbacks and mutually exclusive groups. | Shared Dart state/callbacks can coordinate close/dismiss and exclusivity. | `compose` | This covers app policy only; global click observation is a separate native capability. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/input/dismiss_coordinator.dart#L1-L44); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/input/palette_group.dart#L1-L37); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1574-L1604) |
| App-local shortcuts, key handling and hover cursors | Local key monitor and cursor controls. | Shortcuts/focus handling and MouseRegion cursor composition. | `compose` | Covers ordinary in-app behavior, not OS-wide keyboard interception or identical raw AppKit event consumption. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L129-L159); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L445-L478); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/shortcuts.dart#L1000-L1040); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L7376-L7439) |
| True system-wide hotkeys | Example uses external hotkey_manager; package keyboard monitor is local. | Needs external native/plugin registration; not a common windowing capability. | `not_in_release` | Capabilities.globalHotkeys=true is not evidence of in-package OS-wide keyboard capture. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/example/lib/main.dart#L4-L44); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L129-L159); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/core/capabilities.dart#L1-L105); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Observe text selection in other applications | No system-wide AX text-selection monitor in initial release. | No common windowing API for another application selection. | `not_in_release` | The release tracker attaches to a local Flutter widget. Later selection-monitor work must not enter this baseline; an accessibility/native extension would be needed. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L49-L93); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L216-L249); [Flutter common window contract](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |

### Native appearance and effects

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Desktop blur and native materials | NSVisualEffectView blur/material support; glass service has OS-version fallback. | BackdropFilter filters rendered Flutter content, not the external desktop. | `extension` | Native desktop materials need extension; scene blur is available through ordinary widgets. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/AppearanceService.swift#L234-L267); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassMaskService.swift#L268-L298); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L492-L519); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Custom paths and animated native glass masks | Arbitrary glass-mask path updates; native rounded-rectangle bounds interpolation. | Dart paths/clipping can style Flutter content; no stock native-material mask control. | `extension` | Native driver interpolates bounds with a supplied corner radius, not arbitrary path topology. Content clipping alone is not equivalent desktop glass. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassMaskService.swift#L629-L680); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassAnimationDriver.swift#L314-L369); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Desktop pixels behind panel as a Flutter Texture | Native screen capture excludes the panel and registers a pixel-buffer texture. | No core desktop capture operation; BackdropFilter samples Flutter scene content. | `extension` | Capture is permission/OS dependent. Needs native capture/plugin code, not just a visual blur widget. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/BackgroundCaptureService.swift#L51-L68); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/BackgroundCaptureService.swift#L119-L151); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenCaptureKitProvider.swift#L56-L90); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L492-L519); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |
| Animate actual window position, size and alpha | Native frame/property animations enable window shake/bounce/fade effects. | Content animations compose in Dart; no generic OS position/alpha animation controls. | `extension` | Flutter setSize can request sizes, but content transforms do not reproduce native frame movement or whole-window alpha. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/AnimationService.swift#L173-L232); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L765-L817); [Flutter](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L359-L381); [Flutter native extension escape hatch](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231) |

### Development lifecycle

| Capability | Initial release | Current Flutter main | Status | Qualification / primary evidence |
|---|---|---|---|---|
| Preserve native windows across hot restart | Advertises persistence and contains native snapshots plus Dart recovery. | macOS engine pre-restart explicitly closes window-controller windows. | `different` | Development capability only: release recovery path is source evidence, not a fresh runtime test; Flutter app can recreate windows after restart. [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/README.md#L13-L20); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/HostService.swift#L95-L116); [Release](https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/core/palette_host.dart#L165-L215); [Flutter engine restart](https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterEngine.mm#L1335-L1342) |

## Synthesis

Flutter main directly covers additional native windows, content-driven sizing, one-way parent following, menu/tooltip use cases, and focused keyboard interaction. Shared data/results, app-local caret tracking, shortcut policy, hover cursors and content visuals can be composed in Flutter/Dart. It also adds genuine parent modality and regular-window state controls beyond the release palette surface. These are capability findings, not a stable-production endorsement.

The remaining native gaps concern independent persistent cross-app panels, configurable desktop placement/stacking/Spaces behavior, retained native hide/show and hidden warmup, desktop click-through/global observation, richer screen/other-app geometry, native desktop materials/masks/capture, and actual OS-frame/alpha animation. Stock satellites/popups offer narrower overlapping behavior; native-handle extensions can supply additional behavior. The row citations establish those distinctions. The initial release is macOS-only and source-inspected here, with no assertion that its advertised behavior was bug-free. System-wide selection monitoring, selective OS click-through and the example's external global-hotkey dependency must not inflate that baseline.

```json
{
  "releaseSha": "3263984b86a415586e3e9abdab682f417b08db24",
  "flutterSha": "b98afb52407777ee1b2544b93b064335ed56e340",
  "date": "2026-11-11",
  "rows": [
    {
      "id": "native_windows",
      "group": "Windows and interaction",
      "capability": "Additional native windows",
      "release": "Creates native panels with Flutter content on macOS.",
      "flutter": "Creates regular, dialog, tooltip, popup and satellite windows.",
      "status": "direct",
      "note": "Equivalent ability to put Flutter content in extra OS windows; platform/type limits are stated separately.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L119-L178"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1517-L1538"
        }
      ]
    },
    {
      "id": "menus_tooltips",
      "group": "Windows and interaction",
      "capability": "Transient menus and nonfocused tooltips",
      "release": "Menu and tooltip presets configure focus and dismissal.",
      "flutter": "Popup supports menu focus/dismissal; tooltip does not take input focus.",
      "status": "direct",
      "note": "Equivalent use cases, with lifecycle differences covered below; no claim of identical dismissal policy.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/config/palette_preset.dart#L26-L49"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L754-L772"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L899-L915"
        }
      ]
    },
    {
      "id": "true_modality",
      "group": "Windows and interaction",
      "capability": "Native parent-modal dialogs",
      "release": "Modal preset centers and focuses a panel; no native modal session established.",
      "flutter": "A dialog with a parent is modal; macOS presents a native sheet.",
      "status": "direct",
      "note": "Flutter adds genuine modality beyond the release preset. direct describes Flutter support, not release parity.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/config/palette_preset.dart#L100-L108"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L287"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L485-L496"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L449-L464"
        }
      ]
    },
    {
      "id": "keyboard_text",
      "group": "Windows and interaction",
      "capability": "Keyboard focus and text entry",
      "release": "Keyable panel and explicit focus path support Flutter input.",
      "flutter": "Regular/dialog activation and popup focus-node routing support keyboard input.",
      "status": "direct",
      "note": "Popup keyboard input routes through an active regular/dialog ancestor; cannotBecomeKey is not evidence of missing popup keys. No release IME/no-activation reliability certification.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L11-L19"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FocusService.swift#L36-L60"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1017-L1041"
        }
      ]
    },
    {
      "id": "content_size",
      "group": "Sizing and placement",
      "capability": "Automatic native size follows content",
      "release": "SizeReporter measures child and requests native resizing.",
      "flutter": "shrinkWrap with resizable:false follows content changes.",
      "status": "direct",
      "note": "With resizable:true Flutter sizes initially, then lets the user resize; that mode stops content tracking.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/widgets/size_reporter.dart#L104-L166"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L259-L278"
        }
      ]
    },
    {
      "id": "manual_size",
      "group": "Sizing and placement",
      "capability": "Explicit size, user resizing and constraints",
      "release": "Supports explicit resizing and borderless edge resizing with minimums.",
      "flutter": "Supports sizes, resizable windows and size constraints.",
      "status": "direct",
      "note": "Constraint enforcement is platform-dependent. At this pin the macOS regular/dialog factories accept but omit forwarding initial constraints; setConstraints and satellite forwarding exist.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FrameService.swift#L222-L241"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L27-L44"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L359-L381"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L88-L124"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L185-L209"
        }
      ]
    },
    {
      "id": "shared_data_results",
      "group": "App composition",
      "capability": "Exchange data, callbacks and results",
      "release": "Host/palette messages and waitForResult.",
      "flutter": "Shared Dart state, callbacks and Futures around Window children.",
      "status": "compose",
      "note": "Same application capability can be composed in Dart; this is not a comparison of messaging formats or code generation.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_messaging.dart#L17-L40"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_messaging.dart#L48-L91"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1574-L1604"
        }
      ]
    },
    {
      "id": "persistent_cross_app",
      "group": "Desktop presence and lifecycle",
      "capability": "Independent floating panels across apps",
      "release": "Floating panel does not hide on app deactivation; parent not required.",
      "flutter": "Stock satellite is parented and hides on macOS deactivation.",
      "status": "different",
      "note": "A regular Flutter window can be independent, but does not supply persistent floating-panel behavior; native extension can change it.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L587-L605"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L628-L639"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "activation",
      "group": "Desktop presence and lifecycle",
      "capability": "Interact without activating the app",
      "release": "Nonactivating creation and focus:false policy; explicit focus removes that style and activates app.",
      "flutter": "macOS satellites are nonactivating panels; popup keyboard activation targets a regular/dialog parent.",
      "status": "partial",
      "note": "Some nonactivating auxiliary interaction overlaps. Neither source proves arbitrary cross-app text input without activation; release focus explicitly activates.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L269"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L66-L105"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FocusService.swift#L42-L56"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L592-L605"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1017-L1041"
        }
      ]
    },
    {
      "id": "hide_retain",
      "group": "Desktop presence and lifecycle",
      "capability": "Hide/show while retaining native window and state",
      "release": "Hide orders panel out; show reuses stored panel.",
      "flutter": "No generic hide/show in common contract; destruction invalidates content.",
      "status": "different",
      "note": "Dart app state may survive close/recreate if held outside the window. Removing Window widget alone leaves the native window valid, and is not a hide API; retained native hide/show needs extension.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L152-L195"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1531-L1533"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "warmup_firstframe",
      "group": "Desktop presence and lifecycle",
      "capability": "Hidden warmup and first-frame reveal",
      "release": "warmUp creates ahead of show; reveal path coordinates resize with a fallback timer.",
      "flutter": "macOS popup/satellite reveal after first frame; no general hidden warmup/reveal control.",
      "status": "partial",
      "note": "First-frame protection overlaps, but not explicit retained hidden warmup. Release show also calls orderFront immediately; do not certify flash-free behavior.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L200-L240"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/VisibilityService.swift#L75-L109"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L570-L577"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L639-L651"
        }
      ]
    },
    {
      "id": "absolute_cursor_position",
      "group": "Sizing and placement",
      "capability": "Absolute screen placement and global cursor anchoring",
      "release": "Native screen coordinates, window anchors and global cursor position.",
      "flutter": "Common controllers expose no arbitrary screen-position/global-cursor operations.",
      "status": "extension",
      "note": "Parent-local anchor rectangles cover in-app popups; arbitrary desktop placement/cursor lookup requires native/plugin code.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/FrameService.swift#L129-L177"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L191-L213"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L933-L943"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "edge_anchoring",
      "group": "Sizing and placement",
      "capability": "Edge anchoring with overflow adjustment",
      "release": "Relative palette placement and edge/gap snapping.",
      "flutter": "Parent anchor rectangle and child/parent edge anchors with flip/slide/resize adjustment.",
      "status": "partial",
      "note": "Flutter directly covers parent-relative placement, not arbitrary independent sibling screen placement.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L379-L408"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L111-L149"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_positioner.dart#L11-L19"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_positioner.dart#L189-L205"
        }
      ]
    },
    {
      "id": "parent_following",
      "group": "Sizing and placement",
      "capability": "Follow a moving parent window",
      "release": "Simple snap follower attaches as a native child.",
      "flutter": "Satellite follows its parent and preserves user-adjusted relative offset.",
      "status": "direct",
      "note": "Equivalent one-way following capability on implemented satellite platforms; Linux satellite factory throws.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L166-L172"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1123"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_linux.dart#L208-L218"
        }
      ]
    },
    {
      "id": "snap_groups",
      "group": "Sizing and placement",
      "capability": "Bidirectional snap relationships and drag auto-snap",
      "release": "Contains bidirectional binding path, proximity detection and drag-end snap.",
      "flutter": "Stock satellite follows one parent; no generic auto-snap or bidirectional group controls.",
      "status": "extension",
      "note": "Release source contains these paths, not proof every group/drag case works. Dart bookkeeping alone cannot generically move independent OS windows.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L132-L149"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L303-L319"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/SnapService.swift#L354-L425"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1123"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "zorder",
      "group": "Desktop integration",
      "capability": "Configurable always-on-top and relative z-order",
      "release": "Front/back, relative ordering and named native window levels/pinning.",
      "flutter": "Built-in child/satellite ordering; no general configurable level/z-order contract.",
      "status": "extension",
      "note": "Stock floating satellite behavior is narrower than arbitrary level and sibling ordering controls.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L48-L108"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L190-L243"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L602-L605"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L637-L640"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "spaces_fullscreen",
      "group": "Desktop integration",
      "capability": "All-Spaces pinning and fullscreen auxiliary overlay",
      "release": "moveToActiveSpace plus fullScreenAuxiliary; pin switches to canJoinAllSpaces.",
      "flutter": "Satellite uses auxiliary/transient/moveToActiveSpace and hides inactive; no generic all-Spaces policy.",
      "status": "extension",
      "note": "Do not confuse Flutter top-level fullscreen support with overlaying another app fullscreen space. OS visibility behavior is source-inspected, not runtime certified.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L265-L269"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ZOrderService.swift#L237-L243"
        },
        {
          "label": "Flutter macOS native",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm#L599-L605"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1106-L1112"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "whole_clickthrough",
      "group": "Input and dismissal",
      "capability": "Whole-window click-through to other apps",
      "release": "setPassthrough toggles NSWindow.ignoresMouseEvents.",
      "flutter": "No generic OS-window click-through setting.",
      "status": "extension",
      "note": "Flutter widget hit testing does not itself pass pointer events through the OS window to other applications.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L525-L538"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "selective_clickthrough",
      "group": "Input and dismissal",
      "capability": "Selective OS click-through regions",
      "release": "Only whole-panel passthrough established; no region-based native hit testing found.",
      "flutter": "No generic selective OS hit-test regions.",
      "status": "not_in_release",
      "note": "Do not credit either side with selective desktop pass-through merely because transparent pixels or IgnorePointer exist; native extension required.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L525-L538"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/KeyablePanel.swift#L54-L75"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "global_outside",
      "group": "Input and dismissal",
      "capability": "Outside-click dismissal across other apps",
      "release": "Local and global mouse monitors report outside clicks.",
      "flutter": "Popup has focus-loss dismissal; no common global outside-click monitor.",
      "status": "partial",
      "note": "Transient dismissal overlaps; global pointer coordinates, events and arbitrary panel dismiss scopes require native extension.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L281-L344"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L899-L915"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "dismiss_groups",
      "group": "Input and dismissal",
      "capability": "App-local dismiss coordination and exclusive groups",
      "release": "Per-palette dismiss callbacks and mutually exclusive groups.",
      "flutter": "Shared Dart state/callbacks can coordinate close/dismiss and exclusivity.",
      "status": "compose",
      "note": "This covers app policy only; global click observation is a separate native capability.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/input/dismiss_coordinator.dart#L1-L44"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/input/palette_group.dart#L1-L37"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L1574-L1604"
        }
      ]
    },
    {
      "id": "local_keys_cursors",
      "group": "Input and dismissal",
      "capability": "App-local shortcuts, key handling and hover cursors",
      "release": "Local key monitor and cursor controls.",
      "flutter": "Shortcuts/focus handling and MouseRegion cursor composition.",
      "status": "compose",
      "note": "Covers ordinary in-app behavior, not OS-wide keyboard interception or identical raw AppKit event consumption.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L129-L159"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L445-L478"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/shortcuts.dart#L1000-L1040"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L7376-L7439"
        }
      ]
    },
    {
      "id": "global_hotkeys",
      "group": "Input and dismissal",
      "capability": "True system-wide hotkeys",
      "release": "Example uses external hotkey_manager; package keyboard monitor is local.",
      "flutter": "Needs external native/plugin registration; not a common windowing capability.",
      "status": "not_in_release",
      "note": "Capabilities.globalHotkeys=true is not evidence of in-package OS-wide keyboard capture.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/example/lib/main.dart#L4-L44"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/InputService.swift#L129-L159"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/core/capabilities.dart#L1-L105"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "visual_composition",
      "group": "App composition",
      "capability": "Content transforms and animated borders",
      "release": "Content-layer rotation/scale plus Dart animated gradient borders.",
      "flutter": "Transform, animation and CustomPaint can compose equivalent content visuals.",
      "status": "compose",
      "note": "Content visuals do not imply moving/resizing the actual native window or changing desktop hit-test bounds.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/TransformService.swift#L110-L137"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/widgets/animated_gradient_border.dart#L63-L126"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L1599-L1648"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L847-L889"
        }
      ]
    },
    {
      "id": "local_caret",
      "group": "App composition",
      "capability": "Track caret in an app text field",
      "release": "TextCursorTracker reads RenderEditable and transforms its local caret rect.",
      "flutter": "RenderEditable caret geometry plus parent-local window anchoring.",
      "status": "compose",
      "note": "Coordinates inside a Flutter view can be composed in Dart; arbitrary desktop conversion is a separate native extension.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L49-L93"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L121-L135"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/editable_text.dart#L5227-L5237"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L933-L943"
        }
      ]
    },
    {
      "id": "system_text_selection",
      "group": "Input and dismissal",
      "capability": "Observe text selection in other applications",
      "release": "No system-wide AX text-selection monitor in initial release.",
      "flutter": "No common windowing API for another application selection.",
      "status": "not_in_release",
      "note": "The release tracker attaches to a local Flutter widget. Later selection-monitor work must not enter this baseline; an accessibility/native extension would be needed.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/positioning/text_cursor_tracker.dart#L49-L93"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L216-L249"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "native_blur",
      "group": "Native appearance and effects",
      "capability": "Desktop blur and native materials",
      "release": "NSVisualEffectView blur/material support; glass service has OS-version fallback.",
      "flutter": "BackdropFilter filters rendered Flutter content, not the external desktop.",
      "status": "extension",
      "note": "Native desktop materials need extension; scene blur is available through ordinary widgets.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/AppearanceService.swift#L234-L267"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassMaskService.swift#L268-L298"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L492-L519"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "native_masks",
      "group": "Native appearance and effects",
      "capability": "Custom paths and animated native glass masks",
      "release": "Arbitrary glass-mask path updates; native rounded-rectangle bounds interpolation.",
      "flutter": "Dart paths/clipping can style Flutter content; no stock native-material mask control.",
      "status": "extension",
      "note": "Native driver interpolates bounds with a supplied corner radius, not arbitrary path topology. Content clipping alone is not equivalent desktop glass.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassMaskService.swift#L629-L680"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/GlassAnimationDriver.swift#L314-L369"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "desktop_capture",
      "group": "Native appearance and effects",
      "capability": "Desktop pixels behind panel as a Flutter Texture",
      "release": "Native screen capture excludes the panel and registers a pixel-buffer texture.",
      "flutter": "No core desktop capture operation; BackdropFilter samples Flutter scene content.",
      "status": "extension",
      "note": "Capture is permission/OS dependent. Needs native capture/plugin code, not just a visual blur widget.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/BackgroundCaptureService.swift#L51-L68"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/BackgroundCaptureService.swift#L119-L151"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenCaptureKitProvider.swift#L56-L90"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/basic.dart#L492-L519"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "native_animation",
      "group": "Native appearance and effects",
      "capability": "Animate actual window position, size and alpha",
      "release": "Native frame/property animations enable window shake/bounce/fade effects.",
      "flutter": "Content animations compose in Dart; no generic OS position/alpha animation controls.",
      "status": "extension",
      "note": "Flutter setSize can request sizes, but content transforms do not reproduce native frame movement or whole-window alpha.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/AnimationService.swift#L173-L232"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/controller/palette_controller.dart#L765-L817"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L359-L381"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "display_geometry",
      "group": "Desktop integration",
      "capability": "Monitor size/DPI, workareas, origins and global cursor",
      "release": "Screen list includes frames, visible workareas, scale and global cursor position.",
      "flutter": "Display exposes size/DPI; no corresponding full workarea/origin/global-cursor contract.",
      "status": "partial",
      "note": "Basic monitor metadata overlaps; full desktop geometry and cursor query require native extension.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L38-L61"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L191-L213"
        },
        {
          "label": "Flutter Display",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/lib/ui/window.dart#L9-L39"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "other_app_bounds",
      "group": "Desktop integration",
      "capability": "Inspect the active other application window",
      "release": "Reads frontmost app and on-screen CGWindow bounds.",
      "flutter": "No common API for enumerating another application windows.",
      "status": "extension",
      "note": "Release returns a matching frontmost-app window, not an accessibility selection rectangle or a general cross-app control system.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/ScreenService.swift#L216-L249"
        },
        {
          "label": "Flutter common window contract",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L66-L106"
        },
        {
          "label": "Flutter native extension escape hatch",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window_macos.dart#L214-L231"
        }
      ]
    },
    {
      "id": "hot_restart",
      "group": "Development lifecycle",
      "capability": "Preserve native windows across hot restart",
      "release": "Advertises persistence and contains native snapshots plus Dart recovery.",
      "flutter": "macOS engine pre-restart explicitly closes window-controller windows.",
      "status": "different",
      "note": "Development capability only: release recovery path is source evidence, not a fresh runtime test; Flutter app can recreate windows after restart.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/README.md#L13-L20"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/HostService.swift#L95-L116"
        },
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/lib/src/core/palette_host.dart#L165-L215"
        },
        {
          "label": "Flutter engine restart",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/engine/src/flutter/shell/platform/darwin/macos/framework/Source/FlutterEngine.mm#L1335-L1342"
        }
      ]
    },
    {
      "id": "top_level_states",
      "group": "Windows and interaction",
      "capability": "Top-level minimize, maximize and fullscreen",
      "release": "Initial package exposes borderless palettes, not these top-level state controls.",
      "flutter": "Regular windows expose minimize, maximize and fullscreen operations/state.",
      "status": "direct",
      "note": "An additional direct Flutter capability beyond the initial release; not a claim that release fullScreenAuxiliary enters fullscreen.",
      "sources": [
        {
          "label": "Release",
          "url": "https://github.com/PrimeCodeSolution/floating_palette/blob/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/macos/Classes/services/WindowService.swift#L249-L287"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L337-L357"
        },
        {
          "label": "Flutter",
          "url": "https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/packages/flutter/lib/src/widgets/_window.dart#L402-L437"
        }
      ]
    }
  ]
}
```
