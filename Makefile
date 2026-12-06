.PHONY: project sync new list check setup
project: sync   ## generate Xcode project (requires `brew install xcodegen`)
	xcodegen generate
sync:
	python3 scripts/widgets.py sync
list:
	python3 scripts/widgets.py list
# usage: make new NAME=battery-ring DESC="Battery level ring"
new:
	python3 scripts/widgets.py new "$(NAME)" "$(DESC)"
check:   ## validate widgets (also run by hooks, pre-commit, CI)
	python3 scripts/validate.py
setup:   ## enable the git pre-commit hook
	git config core.hooksPath .githooks
