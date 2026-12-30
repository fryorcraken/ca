# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# inherit-parent or auto as a value: the role runs on the session model (omit Agent model). Alias entries in a panel list still count toward its fan-out.
# No fable in any role.
# Swarm workers and panels mix sonnet high and opus medium as appropriate. For swarm workers, sonnet high is the default; use opus medium for a worker whose task needs more judgment.
# defaults: 3
# budget: medium (high)
feature, refactoring: opus high
bug-fix: opus high
perf-issue: opus high
hillclimb: opus high
judgment and prose: opus high
arena runners: opus medium, sonnet high
arena cross-judge pool: opus medium, sonnet high
swarm workers: sonnet high
interrogate reviewers: opus medium, sonnet high
