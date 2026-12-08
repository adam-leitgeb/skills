# ---------------------------------------------------------------------------
# Drop this target into each project's Makefile (or copy this file as-is).
#
#   make update_skills              # syncs what .claude/skills.conf asks for
#   make update_skills TYPE=kmp     # first run: sets the project type
#
# It clones the central skills repo to a temp dir, runs the sync against THIS
# project, and cleans up. Project-specific skills/rules are preserved.
#
# The first run writes .claude/skills.conf (the project's type plus any
# include/exclude lists) and adds a SessionStart hook to .claude/settings.json,
# so every new Claude Code session re-runs this target on its own.
# ---------------------------------------------------------------------------

# Where the central skills repo lives. Override to point elsewhere:
#   SKILLS_REPO=git@github.com:adam-leitgeb/skills.git
# Or point at a local clone for testing:
#   make update_skills SKILLS_REPO=/Users/adam/Developer/fosh\ labs/skills
SKILLS_REPO ?= git@github.com:adam-leitgeb/skills.git
SKILLS_REF  ?= main
TYPE        ?=

.PHONY: update_skills
update_skills:
	@tmp="$$(mktemp -d)"; \
	trap 'rm -rf "$$tmp"' EXIT; \
	if [ -d "$(SKILLS_REPO)/.git" ]; then \
		cp -R "$(SKILLS_REPO)/." "$$tmp/"; \
	else \
		git clone --quiet --depth 1 --branch "$(SKILLS_REF)" "$(SKILLS_REPO)" "$$tmp" \
			|| { echo "skills: not synced — could not fetch $(SKILLS_REPO)" >&2; exit 1; }; \
	fi; \
	bash "$$tmp/scripts/update-skills.sh" --project "$(CURDIR)" $(if $(TYPE),--type $(TYPE),)
