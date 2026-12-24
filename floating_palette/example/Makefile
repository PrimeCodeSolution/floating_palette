APP = build/macos/Build/Products/Debug/example.app

.PHONY: build resign open attach dev run

# Build native (only needed when Swift/entitlements change)
build:
	flutter build macos --debug

# Re-sign with stable team-cert DR (run once after first build, or after native changes)
resign:
	@./resign.sh "$(APP)"

# Open the already-built app
open:
	open "$(APP)"

# Attach Flutter tools for hot reload (Dart changes only, no rebuild)
attach:
	flutter attach -d macos

# Normal dev session: open built app + attach for hot reload
dev: open attach

# Full rebuild cycle (native code changed): build → resign → open → attach
run: build resign open attach
