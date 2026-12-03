const { test, before, after } = require("node:test")
const assert = require("node:assert/strict")
const { createServer } = require("node:http")
const { readFileSync, existsSync } = require("node:fs")
const { chromium } = require("playwright-core")

let server, browser, origin
const modifier = process.platform === "darwin" ? "Meta" : "Control"
const paths = {
  "/application.js": "app/javascript/application.js",
  "/highlight.min.js": "app/assets/javascripts/highlight.min.js",
  "/application.css": "app/assets/stylesheets/application.css"
}

before(async () => {
  server = createServer((request, response) => {
    const url = new URL(request.url, "http://localhost")
    if (paths[url.pathname]) {
      response.setHeader("Content-Type", url.pathname.endsWith(".css") ? "text/css" : "text/javascript")
      response.end(readFileSync(paths[url.pathname]))
      return
    }
    const language = ["ruby", "python", "go", "cpp"].includes(url.searchParams.get("language"))
      ? url.searchParams.get("language") : "ruby"
    response.setHeader("Content-Type", "text/html")
    response.end(`<!doctype html><html><head>
      <link rel="stylesheet" href="/application.css">
      <script defer src="/highlight.min.js"></script>
      <script type="module" src="/application.js"></script>
      </head><body>
      <nav aria-label="Programming language">
      <a href="/?language=ruby">Ruby</a><a href="/?language=python">Python</a>
      <a href="/?language=go">Go</a><a href="/?language=cpp">C++</a></nav>
      <form><label for="code">Source code</label>
      <p id="code-editor-shortcuts" data-editor-shortcuts hidden>Escape then Tab to move focus.</p>
      <div class="code-editor-container" data-syntax-language="${language}">
      <pre class="code-highlight" aria-hidden="true"></pre>
      <textarea id="code" name="attempt[code]" rows="16" spellcheck="false" wrap="off" class="code-editor" data-submit-on-ctrl-enter></textarea>
      </div><button type="submit">Submit</button></form></body></html>`)
  })
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve))
  origin = `http://127.0.0.1:${server.address().port}`
  const candidates = [
    process.env.CHROME_PATH,
    "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe",
    "C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe",
    "/usr/bin/google-chrome",
    "/usr/bin/chromium"
  ]
  const executablePath = candidates.find((candidate) => candidate && existsSync(candidate))
  if (!executablePath) throw new Error("Set CHROME_PATH to a Chrome or Chromium executable")
  browser = await chromium.launch({ executablePath, headless: true })
})

after(async () => {
  if (browser) await browser.close()
  if (server) await new Promise((resolve) => server.close(resolve))
})

test("the selected grammar highlights unfinished source without interpreting HTML", async () => {
  const page = await browser.newPage()
  for (const [language, code] of Object.entries({
    ruby: "def broken(\n  # <img src=x onerror=alert(1)>",
    python: "def broken(\n  # <img src=x onerror=alert(1)>",
    go: "func broken(\n  // <img src=x onerror=alert(1)>",
    cpp: "class Broken {\n  // <img src=x onerror=alert(1)>"
  })) {
    await page.goto(`${origin}/?language=${language}`)
    await page.getByLabel("Source code").fill(code)
    assert.equal(await page.locator(".code-highlight").textContent(), code)
    assert.ok(await page.locator(".code-highlight .hljs-keyword").count() > 0, language)
    assert.equal(await page.locator(".code-highlight img").count(), 0)
    assert.equal(await page.getByLabel("Source code").inputValue(), code)
  }
  await page.close()
})

test("typing, paste, selection, scrolling, undo and submission use the unchanged textarea", async () => {
  const context = await browser.newContext({ permissions: ["clipboard-read", "clipboard-write"] })
  const page = await context.newPage()
  await page.goto(origin)
  const field = page.getByLabel("Source code")
  const code = `def example\n${("  puts 'a very long line'".repeat(80) + "\n").repeat(30)}end\n`
  await field.fill(code)
  await field.evaluate((element) => { element.setSelectionRange(4, 11) })
  const pastedText = "replacement\n  # indented comment"
  await page.evaluate((text) => navigator.clipboard.writeText(text), pastedText)
  await field.press(`${modifier}+v`)
  const pasted = code.replace("example", pastedText)
  assert.equal(await field.inputValue(), pasted)
  assert.equal(await field.evaluate((element) => element.selectionStart), 4 + pastedText.length)
  await field.press(`${modifier}+z`)
  assert.equal(await field.inputValue(), code)
  await field.press(`${modifier}+Shift+z`)
  assert.equal(await field.inputValue(), pasted)
  await field.evaluate((element) => {
    element.scrollLeft = 300
    element.scrollTop = 100
    element.dispatchEvent(new Event("scroll"))
  })
  const positions = await page.locator(".code-editor-container").evaluate((container) => {
    const field = container.querySelector("textarea")
    const highlight = container.querySelector("pre")
    return [highlight.scrollLeft, highlight.scrollTop, field.scrollLeft, field.scrollTop]
  })
  assert.deepEqual(positions, [300, 100, 300, 100])
  await field.evaluate((element) => {
    element.scrollLeft = element.scrollWidth
    element.scrollTop = element.scrollHeight
    element.dispatchEvent(new Event("scroll"))
  })
  const endPositions = await page.locator(".code-editor-container").evaluate((container) => {
    const field = container.querySelector("textarea")
    const highlight = container.querySelector("pre")
    return [highlight.scrollLeft, highlight.scrollTop, field.scrollLeft, field.scrollTop]
  })
  assert.deepEqual(endPositions.slice(0, 2), endPositions.slice(2))
  await page.evaluate(() => {
    document.querySelector("form").addEventListener("submit", (event) => {
      event.preventDefault()
      window.submittedCode = new FormData(event.target).get("attempt[code]")
    })
  })
  await field.press("Control+Enter")
  assert.equal(await page.evaluate(() => window.submittedCode), pasted)
  await context.close()
})

test("Tab and Shift+Tab apply the selected language's indentation to the current line", async () => {
  const page = await browser.newPage()
  const source = "return value"
  for (const [language, width] of Object.entries({ ruby: 2, python: 4, go: 2, cpp: 2 })) {
    await page.goto(`${origin}/?language=${language}`)
    const field = page.getByLabel("Source code")
    await field.fill(source)
    await field.press("Tab")
    assert.equal(await field.inputValue(), " ".repeat(width) + source, language)
    assert.equal(await field.evaluate((element) => element.selectionStart), source.length + width)
    await field.press("Shift+Tab")
    assert.equal(await field.inputValue(), source, language)
  }
  await page.close()
})

test("a backward selection keeps its endpoints when the selected lines are indented", async () => {
  const page = await browser.newPage()
  await page.goto(origin)
  const field = page.getByLabel("Source code")
  const source = "alpha\n  beta\ngamma"
  const indented = "  alpha\n    beta\ngamma"
  const selection = () => field.evaluate(({ selectionStart, selectionEnd, selectionDirection }) =>
    [selectionStart, selectionEnd, selectionDirection])
  await field.fill(source)
  await field.evaluate((element) => element.setSelectionRange(2, element.value.indexOf("gamma"), "backward"))
  await field.press("Tab")
  assert.equal(await field.inputValue(), indented)
  assert.equal(await page.locator(".code-highlight").textContent(), indented)
  assert.deepEqual(await selection(), [4, indented.indexOf("gamma"), "backward"])
  await field.press("Shift+Tab")
  assert.equal(await field.inputValue(), source)
  assert.deepEqual(await selection(), [2, source.indexOf("gamma"), "backward"])
  await field.press(`${modifier}+z`)
  assert.equal(await field.inputValue(), indented)
  await field.press(`${modifier}+Shift+z`)
  assert.equal(await field.inputValue(), source)
  await page.close()
})

test("Enter copies leading whitespace and blank lines remain editable", async () => {
  const page = await browser.newPage()
  await page.goto(origin)
  const field = page.getByLabel("Source code")
  await field.fill("first\n\t  second")
  await field.press("Enter")
  assert.equal(await field.inputValue(), "first\n\t  second\n\t  ")
  await field.press("Shift+Tab")
  assert.equal(await field.inputValue(), "first\n\t  second\n  ")
  await field.press(`${modifier}+z`)
  assert.equal(await field.inputValue(), "first\n\t  second\n\t  ")
  await field.fill("")
  await field.press("Tab")
  assert.equal(await field.inputValue(), "  ")
  await field.press("Shift+Tab")
  assert.equal(await field.inputValue(), "")
  await page.close()
})

test("Escape allows keyboard navigation and the submission shortcut requires an enabled button", async () => {
  const page = await browser.newPage()
  await page.goto(origin)
  const field = page.getByLabel("Source code")
  const submit = page.getByRole("button", { name: "Submit" })
  assert.equal(await field.getAttribute("aria-describedby"), "code-editor-shortcuts")
  assert.equal(await page.locator("#code-editor-shortcuts").isVisible(), true)
  await field.press("Escape")
  await page.keyboard.press("Tab")
  assert.equal(await submit.evaluate((button) => button === document.activeElement), true)
  await field.press("Escape")
  await page.keyboard.press("Shift+Tab")
  assert.equal(await page.getByRole("link", { name: "C++" }).evaluate((link) => link === document.activeElement), true)
  await page.evaluate(() => {
    document.querySelector("form").addEventListener("submit", (event) => {
      event.preventDefault()
      window.submissions = (window.submissions || []).concat(new FormData(event.target).get("attempt[code]"))
    })
  })
  await field.fill("return value")
  await field.press("Tab")
  await submit.evaluate((button) => { button.disabled = true })
  await field.press("Control+Enter")
  assert.equal(await page.evaluate(() => window.submissions), undefined)
  await submit.evaluate((button) => { button.disabled = false })
  await field.press("Control+Enter")
  await field.press("Meta+Enter")
  assert.deepEqual(await page.evaluate(() => window.submissions), ["  return value", "  return value"])
  await page.close()
})

test("language navigation uses the new grammar and a missing library leaves a usable field", async () => {
  const page = await browser.newPage()
  await page.goto(origin)
  await page.getByRole("link", { name: "Python" }).click()
  await page.getByLabel("Source code").fill("def example():")
  assert.equal(await page.locator("[data-syntax-language]").getAttribute("data-syntax-language"), "python")
  assert.equal(await page.locator(".hljs-keyword").first().textContent(), "def")
  await page.route("**/highlight.min.js", (route) => route.abort())
  await page.getByRole("link", { name: "Go", exact: true }).click()
  const field = page.getByLabel("Source code")
  await field.fill("func incomplete(")
  await field.press("Tab")
  assert.equal(await field.inputValue(), "  func incomplete(")
  assert.equal(await page.locator(".code-highlight").isVisible(), false)
  assert.notEqual(await field.evaluate((element) => getComputedStyle(element).color), "rgba(0, 0, 0, 0)")
  await page.close()
})

test("a highlighting error restores visible editable text and later input can recover", async () => {
  const page = await browser.newPage()
  await page.goto(origin)
  await page.evaluate(() => {
    window.originalHighlight = window.hljs.highlight
    window.hljs.highlight = () => { throw new Error("test failure") }
  })
  const field = page.getByLabel("Source code")
  await field.fill("broken(")
  assert.equal(await page.locator(".code-editor-container").getAttribute("class"), "code-editor-container")
  assert.notEqual(await field.evaluate((element) => getComputedStyle(element).color), "rgba(0, 0, 0, 0)")
  await page.evaluate(() => { window.hljs.highlight = window.originalHighlight })
  await field.press("End")
  await field.press("a")
  assert.equal(await field.inputValue(), "broken(a")
  assert.ok(await page.locator(".code-editor-container").evaluate((element) => element.classList.contains("is-highlighted")))
  await page.close()
})

test("the labeled form remains usable without JavaScript", async () => {
  const context = await browser.newContext({ javaScriptEnabled: false })
  const page = await context.newPage()
  await page.goto(origin)
  const field = page.getByLabel("Source code")
  const source = "def example\n  1\nend"
  await field.fill(source)
  assert.equal(await field.inputValue(), source)
  assert.equal(await page.locator("#code-editor-shortcuts").isVisible(), false)
  assert.equal(await page.locator(".code-highlight").isVisible(), false)
  assert.notEqual(await field.evaluate((element) => getComputedStyle(element).color), "rgba(0, 0, 0, 0)")
  await field.press("Tab")
  assert.equal(await page.getByRole("button", { name: "Submit" }).evaluate((button) => button === document.activeElement), true)
  await Promise.all([
    page.waitForURL((url) => url.searchParams.get("attempt[code]")?.replace(/\r\n/g, "\n") === source),
    page.getByRole("button", { name: "Submit" }).click()
  ])
  await context.close()
})
