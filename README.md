# Grant Tracking: a sample MissionFlow plugin

A small plugin that shows three things a plugin can hold, and how to test them.
Copy it to start your own.

| Part | Where | What it does |
| --- | --- | --- |
| Objects | `objects/` | Adds **Funders** and **Grants**. A grant looks up its funder |
| Logic | `logic/index.ts` | Before a grant is saved, it refuses an amount of zero or less, asks for the amount of an awarded grant, and gives an awarded grant a report deadline 90 days later. Every day, it logs the reports due in the next two weeks |
| Screen | `logic/overview.ts` | **Grants by funder**: pick a funder or status, or type to search, and the figures and table update in place |
| Screen | `logic/board.ts` | **Grants by status**: a kanban board with a column for each status. Pick another status on a card to move it |
| Tests | `tests/` | Use the plugin in a real MissionFlow, as staff would. See [its README](tests/README.md) |

`mission-flow-plugin.json` ties them together. It asks for no permissions,
because it only uses its own objects.

## Trying the plugin

Publish this folder as its own git repository, tag it `v1.0.0`, and install it
in **Setup › Plugins** by the repository's address. The
[plugins documentation](https://github.com/clutchlabsapp/mission-flow/blob/main/docs/admin/plugins.md) explains every part.
