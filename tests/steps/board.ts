// Sentences about this plugin's kanban board, the "Grants by status" screen.
import { type Page, expect } from '@playwright/test'
import type { DataTable } from 'playwright-bdd'
import { Then, When } from '../harness/fixtures.ts'
import { valueOf } from './mission-flow.ts'

const columns = (page: Page) => page.locator('.plugin-screen > .screen-row > .card')
const cards = '.card-body > .card'
const card = (page: Page, grant: string) => columns(page).locator(cards, { has: page.getByRole('link', { name: grant, exact: true }) })

/** The whole board: these columns and cards and no others, in this order. */
Then('the board shows:', async ({ page }, table: DataTable) => {
  const [titles, ...rows] = table.raw()
  await expect(columns(page).locator('> .card-body > .card-title')).toHaveText(titles)
  for (const i of titles.keys()) {
    const names = rows.map((cells) => cells[i]).filter(Boolean)
    await expect(columns(page).nth(i).locator(cards).getByRole('link')).toHaveText(names)
  }
})

Then('the card {string} says {string}', async ({ page }, grant: string, line: string) => {
  const said = line.replace(/\{(.+?)\}/g, (_, day: string) => valueOf(day))
  await expect(card(page, grant).getByText(said, { exact: true })).toBeVisible()
})

Then('the card {string} has the status {string}', async ({ page }, grant: string, status: string) => {
  await expect(card(page, grant).getByLabel('Status').locator('option:checked')).toHaveText(status)
})

When('I pick the status {string} on the card {string}', async ({ page }, status: string, grant: string) => {
  await card(page, grant).getByLabel('Status').selectOption({ label: status })
})

When('I open the card {string}', ({ page }, grant: string) => card(page, grant).getByRole('link').click())

/** MissionFlow lines columns up by their bottoms and sizes them to their text,
 *  so the plugin pads them. This fails if that padding no longer fits. */
Then('the board\'s columns are level, side by side and the same size', async ({ page }) => {
  const boxes = await columns(page).evaluateAll((all) => all.map((column) => {
    const { x, y, right, width } = column.getBoundingClientRect()
    return { x, y, right, width }
  }))
  expect(boxes.length).toBeGreaterThan(1)
  for (const [i, box] of boxes.entries()) {
    expect(Math.abs(box.y - boxes[0].y), `column ${i + 1}'s top against the first's`).toBeLessThanOrEqual(1)
    expect(Math.abs(box.width - boxes[0].width), `column ${i + 1}'s width against the first's`).toBeLessThanOrEqual(1)
    if (i) expect(box.x, `column ${i + 1} is to the right of column ${i}`).toBeGreaterThanOrEqual(boxes[i - 1].right)
  }
})
