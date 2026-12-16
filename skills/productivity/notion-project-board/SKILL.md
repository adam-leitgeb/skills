---
name: notion-project-board
description: Create a new, empty Notion board for a project, either the milestones board on the project's root page or a tasks (ticket) board on a work-stream page. Use when the user asks for a Notion board ("create a Notion board for <project>", "set up a tasks board in Notion"). Not for creating or editing individual tickets.
argument-hint: "<project name> or the Notion page URL the board belongs on"
---

# Create a Notion project board

Appends a heading, a legend, an inline database and a board view to the end of a Notion
page through the Notion MCP. The board ships empty: this skill never creates tickets.

## Which board

| | Milestone board | Ticket board |
|---|---|---|
| Lives on | the project root page | a work-stream page (Mobile Apps, Backend, Admin Console…) |
| Heading | `# Milestones` | `# Tasks` |
| Title | `<project> Milestones` | `<work-stream> Tasks` |
| One row is | a whole milestone (`M4.3 — Emergency Contacts`) | one ticket, usually one PR |
| `Layer` property | yes: the milestone's work-stream | no |
| How many | exactly one per project | one per active work-stream |

Rows never cross levels: tickets go on work-stream boards, and the root board gets one row
per milestone, its status hand-synced from the tickets under it. Reference: in Guardian the
root page holds `Guardian Milestones` and the `Mobile Apps` page holds `Mobile Apps Tasks`.

## Two choices not to undo

- `Status` is a `select`, not a `status` property: the MCP DDL cannot customize a `status`
  property's options (creation yields only `Not started` / `In progress` / `Done`, and
  `ALTER COLUMN "Status" SET STATUS(...)` is a parse error), while a `select` controls
  names, colors and column order.
- `Ready for development` is a checkbox, not a Status column: it is an attribute of a row,
  not a stage of work, and as a fourth kanban column it forced a false ordering and went
  stale. An older board may still carry it as a fourth column: leave it, and do not
  migrate a board the user has not asked you to touch.

## 1. Resolve page, kind and title, with one confirmation

- Given a URL or page name, `notion-fetch` it and note the page id; otherwise
  `notion-search` the project name. A ticket board's target is the work-stream page, not
  the root: descend to it if needed.
- The kind follows from the page level: root gets the milestone board, a work-stream page
  a ticket board. Do not double a suffix the page title already carries: on a page named
  `Mobile Apps Tasks` the title stays `Mobile Apps Tasks`.
- Milestone board: the `Layer` options are the project's work-stream names, by default
  the sub-pages under the root page's "Work-streams" heading; otherwise ask.
- Check the page does not already hold a board: this skill always creates a new data
  source, and the MCP cannot delete one it should not have made.
- Confirm it all, a milestone board's `Layer` options included, with the user in one message.

## 2. Append the heading and legend

`notion-update-page` with `command: "insert_content"`, `position: {type: "end"}` on the
target page id, before creating the database so the board lands after it. Insert exactly
the kind's heading from the table, a blank line and one legend paragraph, the text inside
the backticks:

- Milestone board: `One row per milestone — day-to-day tickets live on the work-stream boards. **Backlog** = not started · **In progress** = being worked on · **Done** = shipped · **Ready for development** ☑ = full spec written, ready for a coding agent`
- Ticket board: `**Backlog** = not started · **In progress** = being worked on · **Done** = merged · **Ready for development** ☑ = full spec written, ready for a coding agent`

## 3. Create the inline database

`notion-create-database` with `parent: {page_id: <target page id>}`, the title from step 1
and this schema (column names double-quoted, option values single-quoted):

```sql
CREATE TABLE (
  "Name" TITLE,
  "Status" SELECT('Backlog':default, 'In progress':blue, 'Done':green),
  "Ready for development" CHECKBOX,
  "Task Type" SELECT('Feature':blue, 'Bug':red, 'Enhancement':green, 'Refactor':yellow, 'Chore':orange, 'Ops':gray, 'Research':pink, 'Design':purple, 'Marketing':brown, 'Content':default, 'Legal':gray, 'Finance':yellow)
)
```

Milestone board: add the line `"Layer" SELECT('Backend':gray, 'Mobile Apps':blue, ...),`
before `"Task Type"`, with the real work-stream names from step 1. Keep the `Status`
option order exactly as above: it is the board's left-to-right column order. Save the
returned database id and data source id (the `collection://…` URL).

Then `notion-update-data-source` with the data source id and `is_inline: true`; without
it the database renders as a sub-page link instead of on the page.

## 4. Create the board view

`notion-create-view` with `database_id`, `data_source_id`, `name: "Board view"`,
`type: "board"` and this `configure` DSL:

```
GROUP BY "Status"
SHOW "Name", "Task Type", "Ready for development"
```

Milestone board: insert `"Layer", ` after `"Name", ` in the `SHOW` line.

## 5. Verify, then hand off

`notion-fetch` the database and the target page, and confirm:

- heading, database title and legend match the kind chosen in step 1, and the page order
  is heading, legend paragraph, inline database;
- the `<views>` block has a `board`-type view grouped by `Status`, and the `Status`
  options are, in order, `Backlog`, `In progress`, `Done`;
- `Ready for development` is a `checkbox`, `Task Type` matches the schema, and `Layer`
  exists only on a milestone board.

`notion-fetch` does not render the board: confirm the columns by the option order and do
not claim to have seen them. Fix a schema mismatch with `notion-update-data-source`
`statements` (`ADD COLUMN` / `DROP COLUMN` / `ALTER COLUMN`), never with a second database.

Then share the board URL and tell the user, every time, the one manual step that remains.
`notion-create-database` always creates a `Default view` (table) as the first tab, Notion
renders the first tab, and the MCP cannot delete, reorder or retype a view, so the inline
embed shows the table until the user opens the database in Notion and deletes the
`Default view` tab (tab ▾ → Delete) or drags `Board view` first. Do not call the leftover
table tab harmless.

## Rows

The MCP cannot trash a database row: `notion-move-pages` it to the data source where it
belongs; only the user can delete it. A cross-board move silently re-creates on the
destination any property it lacks (a same-named property of a different type lands as
`Status 1`; a new `status`-type column back-fills every existing row), so after one,
re-fetch the destination schema and `DROP COLUMN` the strays with
`notion-update-data-source` `statements`.
