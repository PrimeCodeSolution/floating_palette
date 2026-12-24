# Persistent utility palettes: contribution notes

Reviewed 2026-11-11. The [feature-request draft](2026-11-11-persistent-utility-palettes.md) is local and unsubmitted. This file is preparation material, not text to paste into the upstream issue or an implementation PR.

## Review decisions

The draft now follows Flutter's current feature-request form: **Use case** and **Proposal**. It separates the user problem from an eventual API design, describes existing alternatives, and asks whether Flutter or an extension should own the missing behavior. Those are explicit requests in the [feature template][feature-template].

The initial scope is ownership, visibility, activation/input, and retained hide/show. Desktop placement, workspace behavior, and arbitrary stacking are separate follow-ups. Always-on-top already has [an issue][always-on-top]; it is related evidence, not a new request to duplicate.

The draft acknowledges that satellites already use `NSPanel`, support nonactivating behavior, and can be reparented. It does not claim plugins are blocked, that a new controller type is required, or that source inspection establishes runtime correctness. It also distinguishes retaining application data from retaining a native surface and widget state.

Public source links replace local research links in the issue body. The source baseline remains pinned to Flutter `b98afb52407777ee1b2544b93b064335ed56e340`. The local migration demo ran on a different revision, `ad96ed121a4fcce6b156a555c2d6a90d84249a5f`; its results must not be attributed to the source baseline or presented as proof of persistent cross-application behavior.

The proposal now explains how the original package informed the request and embeds its existing [floating-clock animation][palette-demo], with a link to the [editor animation][editor-demo]. Both assets are pinned to the initial release, `3263984b86a415586e3e9abdab682f417b08db24`. Their public URLs were checked and the downloaded bytes matched the release and local assets. The animations are WebP files; no conversion or new recording was needed.

The clock illustrates independent dragging and visibility above the moving example window. The editor illustrates the original editing and virtual-keyboard workflow. These are recordings of the original native-panel implementation, which used separate engines. They provide visual prior work; they do not establish behavior of the new Flutter windowing implementation, focus across application switches, IME correctness, or Windows/Linux support.

## Submission path

### 1. Verify the evidence and related issues

Review the draft in the contributor's own words and verify any reproduction before posting. Flutter's [AI contribution policy][ai-policy] requires verification of AI-assisted output and emphasizes concise, useful reports and human discussion. Assistance does not replace the contributor's understanding, authorship, or responsibility under the CLA.

Search again for related work immediately before submission. The review checked issue titles for windowing and always-on-top, plus searches for nonactivating and floating-palette terminology. It found [#30701][multi-window], [#142631][windowing-tracker], and [#79840][always-on-top], but that bounded search is not an assurance that no overlapping proposal exists. Update an existing issue if it covers the same behavior.

For a current-behavior demonstration, use Flutter's [multiple_windows reference application][reference-app], whose [satellite creation path][reference-creation] is available at the pinned revision. Create a satellite, then activate another application and record the visibility change. The proposed persistent behavior is a feature request, not a defect in the existing satellite contract.

Capture the actual SDK revision, OS version, configuration, and steps used; do not infer runtime results from a source link.

The existing package animations already supply recorded prior work. A useful follow-up would be a focused example of the current Flutter behavior and any specific lifecycle or focus limitation that cannot be handled by a plugin using the native handle. Keep those observations tied to the SDK revision actually tested. The package recordings do not substitute for that comparison or for testing an eventual implementation.

### 2. Open or update the feature request

Use Flutter's [Feature request form][feature-form]. Paste the draft's **Use case** and **Proposal** into their corresponding fields, including the link definitions. Use the first heading's text as the title. Keep this preparation file, private paths, and unrelated package history out of the issue.

This is a request to agree on a use case and scope, not an approved design. Labels and ownership are triage decisions; a contributor without label permissions can ask a maintainer to route it to the desktop/windowing owners. Do not promise an engine-only change: the eventual solution may involve the Dart framework, desktop embedders, or an extension package.

### 3. Use an RFC when the agreed design reaches that threshold

Flutter's current [design-document guide][design-guide] and [RFC review process][rfc-process] distinguish localized changes from architectural or cross-subsystem contract changes. A localized fix using existing contracts may need only an issue/PR. A design changing framework/engine/embedder boundaries or introducing the relevant protocol changes requires an RFC before production implementation. The number of files touched does not determine that threshold.

If an RFC is needed:

1. Start from the current [RFC template][rfc-template] in `flutter/rfc`, including its YAML frontmatter. Fill in the real author identity and dates; do not invent attribution, approval, or a permanent RFC number.
2. Confirm the primary category with maintainers. **430, Desktop Embedders**, is a reasonable starting point for an embedder-led solution; include other affected categories as appropriate. Use the provisional filename `rfc/430.0000-persistent-utility-palettes.md` only if that category is confirmed. [Taxonomy][taxonomy]
3. Write the template's Overview, Goals, Background, Technical details, Testing, and Alternatives Considered sections; add Rollout if needed. Unlike the feature request, this stage needs a concrete recommendation, proposed API behavior, platform mappings, failure/unsupported semantics, lifecycle ordering, and a test strategy. Resolve the plugin-versus-core question rather than leaving every direction open.
4. Open a **draft RFC PR** and link the underlying feature issue. Link that PR from the existing issue, or use the [design-document tracking form][design-form] if a separate tracking issue is needed. That form requires an RFC PR URL. Ask a maintainer to add `design doc` if necessary.
5. Iterate with the shepherd and affected subsystem reviewers. Binding design approval is recorded on the RFC PR; a meeting, issue discussion, or this local draft does not grant it. The provisional `.0000` number is replaced before merge according to the RFC process.

Use the current Markdown/RFC instructions rather than copying the Google Docs workflow found in older contribution material. The current design-document guide explicitly identifies that workflow as historical.

### 4. Submit implementation separately

Engine work is contributed to `flutter/flutter`, with native engine code under `engine/src/flutter/`. Follow the current [contribution guide][contributing] and [engine setup guide][engine-setup] once there is an agreed implementation direction.

Keep the implementation scoped to the agreed behavior. Include framework tests for controller/policy semantics, native tests for ownership and teardown, and integration coverage for platform input and lifecycle behavior where applicable. Explicitly record which platforms and interactions were actually exercised.

Use the repository's [PR template][pr-template] and preserve its checklist. Link the problem issue and approved RFC where applicable; complete the CLA, documentation, testing, and breaking-change requirements that apply. For a new capability, the current checklist also asks for a website documentation issue/PR, or verification that none is needed. Do not mark checks complete before doing them.

## Existing examples reviewed

- [WindowScope simplification proposal, #189210][scope-proposal]: states existing behavior, supplies small code examples, then makes a narrow request. Useful for the issue's focus; it is not a required template or an approval of this palette proposal.
- [Satellite controller PR, #182903][satellite-pr]: separates introduction of the Dart interface and tests from later native implementations, and explicitly reports unsupported platform paths. Useful for scoping eventual implementation slices.
- [RFC 210.0001, Parallel OpenGLES Linking in Impeller][engine-rfc-example]: connects a concrete engine problem to technical changes, testing, and alternatives. Useful for the level of detail a later engine RFC needs, rather than as evidence for palette behavior.
- [Extensible-enums tracking issue, #189696][tracking-example]: links to an RFC PR and briefly states the problem. Useful for the distinction between an initial feature request and an RFC tracking issue.

## Remaining evidence

The polished issue includes existing visual prior work and is suitable for contributor review. A focused current-Flutter example, evidence for any proposed new extension hook, and Windows/Linux feasibility work remain follow-ups. The API choice, RFC category, and implementation scope remain subject to maintainer discussion.

[feature-template]: https://github.com/flutter/flutter/blob/main/.github/ISSUE_TEMPLATE/03_feature_request.yml
[feature-form]: https://github.com/flutter/flutter/issues/new?template=03_feature_request.yml
[design-form]: https://github.com/flutter/flutter/issues/new?template=07_design_doc.yml
[ai-policy]: https://github.com/flutter/flutter/blob/main/CONTRIBUTING.ai.md
[design-guide]: https://github.com/flutter/flutter/blob/main/docs/contributing/Design-Documents.md
[rfc-process]: https://github.com/flutter/rfc/blob/main/rfc/000.0002-flutter-rfc-review-process.md
[rfc-template]: https://github.com/flutter/rfc/blob/main/rfc/000.0003-rfc-template.md
[taxonomy]: https://github.com/flutter/rfc/blob/main/rfc/000.0001-flutter-architecture-and-reference-taxonomy.md
[reference-app]: https://github.com/flutter/flutter/tree/b98afb52407777ee1b2544b93b064335ed56e340/examples/multiple_windows
[reference-creation]: https://github.com/flutter/flutter/blob/b98afb52407777ee1b2544b93b064335ed56e340/examples/multiple_windows/lib/app/main_window.dart
[multi-window]: https://github.com/flutter/flutter/issues/30701
[windowing-tracker]: https://github.com/flutter/flutter/issues/142631
[always-on-top]: https://github.com/flutter/flutter/issues/79840
[contributing]: https://github.com/flutter/flutter/blob/main/CONTRIBUTING.md
[engine-setup]: https://github.com/flutter/flutter/blob/main/docs/engine/contributing/Setting-up-the-Engine-development-environment.md
[pr-template]: https://github.com/flutter/flutter/blob/main/.github/PULL_REQUEST_TEMPLATE.md
[scope-proposal]: https://github.com/flutter/flutter/issues/189210
[satellite-pr]: https://github.com/flutter/flutter/pull/182903
[engine-rfc-example]: https://github.com/flutter/rfc/blob/main/rfc/210.0001-parallel-gles-linking.md
[tracking-example]: https://github.com/flutter/flutter/issues/189696
[palette-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-clock.webp
[editor-demo]: https://raw.githubusercontent.com/PrimeCodeSolution/floating_palette/3263984b86a415586e3e9abdab682f417b08db24/floating_palette/doc/demo-notion.webp
