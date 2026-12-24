// The "Grants by status" screen: a kanban board with a column for each status.
// MissionFlow's screens can't drag, so each card has a dropdown that moves it.
import { records } from "mission-flow"
import { money } from "./overview"

interface State {
  problem: { grant: string; why: string } | null // why the last move was refused
}

const statuses = [
  { value: "applied", label: "Applied" },
  { value: "awarded", label: "Awarded" },
  { value: "declined", label: "Declined" },
]
const noStatus = { value: "", label: "No status" }

// The most cards in a column. A screen can hold 2,000 pieces.
const most = 50

// MissionFlow sizes a column to its text and lines columns up by their
// bottoms. So blank lines at the end of each one make them all as wide and as
// tall as each other. These are the heights MissionFlow draws, in pixels.
const cardHeight = 262.5
const textHeight = 35 // a line, and the gap of 14 under it

const blank = "\u00a0" // a space that MissionFlow doesn't collapse

const text = (value: string, tone?: string) => ({ type: "text", text: value || blank, ...(tone ? { tone } : {}) })
const shorten = (value: string, length: number) => (value.length > length ? value.slice(0, length - 1).trimEnd() + "…" : value)

/** Blank pieces that fill the height given, plus one line as wide as a column. */
function filler(height: number, width: number) {
  // MissionFlow draws empty stats 20 pixels tall, an empty row 14, and a line
  // of text 35. Together they make any height a column needs.
  const stats = (7 - (Math.round(height) % 7)) % 7
  const sevens = (Math.round(height) - stats * 20) / 7
  const rows = [0, 1, 2, 3, 4].find((n) => (sevens - 2 * n) % 5 === 0)!
  const lines = 1 + Math.max(0, (sevens - 2 * rows) / 5)
  return [
    ...Array(lines).fill(text(blank.repeat(width))),
    ...Array(rows).fill({ type: "row", children: [{ type: "text", text: "" }] }),
    ...Array(stats).fill({ type: "stats", items: [] }),
  ]
}

// Every card has a name, three lines and a dropdown, so all are one height.
function card(grant: any, letters: number) {
  const { name, amount, deadline, status } = grant.data
  const facts = [
    shorten(grant.references.funder?.label ?? "", letters),
    amount == null ? "" : money(amount),
    deadline ? `Report due ${deadline}` : "",
  ].filter(Boolean)
  return {
    type: "card",
    children: [
      { type: "link", text: shorten(name, letters), object: "grants__grant", id: grant.id },
      ...[0, 1, 2].map((i) => text(facts[i] ?? "")),
      {
        type: "select", name: `status_${grant.id}`, label: "Status", value: status ?? "", onChange: "move",
        options: status ? statuses : [noStatus, ...statuses],
      },
    ],
  }
}

export const board = {
  render(state: State | null) {
    const columns = [noStatus, ...statuses]
      .map(({ value, label }) => {
        const found = records.find("grants__grant", {
          filters: [value ? { field: "status", op: "eq", value } : { field: "status", op: "isNull" }],
          sortField: "deadline", sortDirection: "asc", pageSize: most,
        })
        const note = !found.total ? "No grants" : found.total > most ? `The first ${most} of ${found.total}` : ""
        const height = found.records.length * cardHeight + (note ? textHeight : 0)
        return { value, title: `${label} (${found.total})`, grants: found.records, note, height }
      })
      // Grants need no status, so show those that have none, if there are any.
      .filter((column) => column.value || column.grants.length)

    const tallest = Math.max(...columns.map((column) => column.height))
    // Four columns fit a laptop's screen only if they're narrower.
    const [width, letters] = columns.length > 3 ? [53, 20] : [70, 32]

    return [
      ...(state?.problem
        ? [{ type: "alert", tone: "danger", text: `${state.problem.grant} wasn't moved. ${state.problem.why}` }]
        : []),
      {
        type: "row",
        children: columns.map((column) => ({
          type: "card",
          title: column.title,
          children: [
            ...(column.note ? [text(column.note, "muted")] : []),
            ...column.grants.map((grant: any) => card(grant, letters)),
            ...filler(tallest - column.height, width),
          ],
        })),
      },
    ]
  },

  // Saves the status picked on a card. The usual checks run, and may refuse it.
  move(_: State | null, event: { name: string; value: string }): State {
    const id = event.name.replace("status_", "")
    try {
      records.update("grants__grant", id, { status: event.value || null })
      return { problem: null }
    } catch (e: any) {
      return { problem: { grant: records.get("grants__grant", id).data.name, why: String(e?.message ?? e) } }
    }
  },
}
