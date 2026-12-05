---
description: Turn Cove's guard check on or off, or show whether it is on
argument-hint: "[on|off|status]"
allowed-tools: Bash(cove guard hook:*)
---

!`cove guard hook $ARGUMENTS`

Tell the user, in one or two sentences, what the output above says: whether Cove's guard check is now on or off, and that the change applies from the next Claude Code session. If the output is a usage message, say the argument must be `on`, `off` or `status`. Do not run anything else.
