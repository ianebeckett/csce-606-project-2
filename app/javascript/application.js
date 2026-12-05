// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails

const replaceEditorText = (field, start, end, text, nextStart = start + text.length, nextEnd = nextStart) => {
  if (field.value.slice(start, end) === text) return true

  const { selectionStart, selectionEnd, selectionDirection } = field
  field.setSelectionRange(start, end)
  const edited = text ? document.execCommand("insertText", false, text) : document.execCommand("delete")
  if (edited) field.setSelectionRange(nextStart, nextEnd, selectionDirection)
  else field.setSelectionRange(selectionStart, selectionEnd, selectionDirection)
  return edited
}

const indentEditorLines = (field, lineStart, indent, outdent) => {
  const { value, selectionStart, selectionEnd } = field
  const lastSelected = selectionEnd > selectionStart ? selectionEnd - 1 : selectionEnd
  const nextNewline = value.indexOf("\n", lastSelected)
  const lastLineEnd = nextNewline === -1 ? value.length : nextNewline
  const prefix = outdent ? "" : indent
  let offset = lineStart
  let nextStart = selectionStart
  let nextEnd = selectionEnd
  const editedLines = value.slice(lineStart, lastLineEnd).split("\n").map((line) => {
    const leadingIndent = line.startsWith("\t") ? 1 : line.slice(0, indent.length).match(/^ */)[0].length
    const removed = outdent ? leadingIndent : 0
    if (selectionStart >= offset) nextStart += prefix.length - Math.min(removed, selectionStart - offset)
    if (selectionEnd >= offset) nextEnd += prefix.length - Math.min(removed, selectionEnd - offset)
    offset += line.length + 1
    return prefix + line.slice(removed)
  })
  return replaceEditorText(field, lineStart, lastLineEnd, editedLines.join("\n"), nextStart, nextEnd)
}

const setUpEditorIndentation = (field, language) => {
  if (!document.queryCommandSupported("insertText") || !document.queryCommandSupported("delete")) return

  const indent = language === "python" ? "    " : "  "
  const shortcuts = field.form?.querySelector("[data-editor-shortcuts]")
  if (shortcuts) {
    shortcuts.hidden = false
    field.setAttribute("aria-describedby", shortcuts.id)
  }

  let tabMovesFocus = false
  field.addEventListener("blur", () => { tabMovesFocus = false })
  field.addEventListener("keydown", (event) => {
    if (event.defaultPrevented || event.isComposing || event.ctrlKey || event.metaKey || event.altKey || field.readOnly) return
    if (event.key === "Escape") {
      tabMovesFocus = true
      return
    }
    if (event.key === "Tab" && tabMovesFocus) {
      tabMovesFocus = false
      return
    }
    if (event.key !== "Tab" && (event.key !== "Enter" || event.shiftKey)) return

    const { value, selectionStart, selectionEnd } = field
    const lineStart = selectionStart === 0 ? 0 : value.lastIndexOf("\n", selectionStart - 1) + 1
    if (event.key === "Tab") {
      if (indentEditorLines(field, lineStart, indent, event.shiftKey)) event.preventDefault()
    } else {
      const leadingWhitespace = value.slice(lineStart, selectionStart).match(/^[ \t]+/)?.[0]
      if (leadingWhitespace && replaceEditorText(field, selectionStart, selectionEnd, "\n" + leadingWhitespace)) {
        event.preventDefault()
      }
    }
  })
}

const setUpCodeEditors = () => {
  document.querySelectorAll("[data-syntax-language]").forEach((container) => {
    if (container.dataset.editorReady) return
    const field = container.querySelector("textarea")
    const highlight = container.querySelector(".code-highlight")
    if (!field || !highlight) return

    const render = () => {
      try {
        if (!window.hljs) throw new Error("Syntax highlighter is unavailable")
        const result = window.hljs.highlight(field.value, {
          language: container.dataset.syntaxLanguage,
          ignoreIllegals: true
        })
        highlight.innerHTML = result.value + (field.value.endsWith("\n") ? "\n" : "")
        highlight.scrollTop = field.scrollTop
        highlight.scrollLeft = field.scrollLeft
        container.classList.add("is-highlighted")
      } catch (error) {
        container.classList.remove("is-highlighted")
        console.error("Syntax highlighting failed; using the plain-text editor.", error)
      }
    }

    field.addEventListener("input", render)
    field.addEventListener("scroll", () => {
      highlight.scrollTop = field.scrollTop
      highlight.scrollLeft = field.scrollLeft
    })
    setUpEditorIndentation(field, container.dataset.syntaxLanguage)
    container.dataset.editorReady = "true"
    render()
  })
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", setUpCodeEditors)
} else {
  setUpCodeEditors()
}

// Ctrl+Enter (Cmd+Enter on macOS) submits a textarea that opts in with
// data-submit-on-ctrl-enter. Its form's button still works without JavaScript.
document.addEventListener("keydown", (event) => {
  const field = event.target
  if (event.defaultPrevented || event.isComposing || event.key !== "Enter" || !(event.ctrlKey || event.metaKey)) return
  if (!(field instanceof HTMLTextAreaElement) || !field.hasAttribute("data-submit-on-ctrl-enter")) return
  const { form } = field
  if (!form) return
  const submitter = Array.from(form.elements).find((control) => control.type === "submit" && !control.matches(":disabled"))
  if (!submitter) return

  event.preventDefault()
  if (!event.repeat) form.requestSubmit(submitter)
})


// Automatically open the practice rating modal

const openPracticeRatingModal = () => {
  const modal = document.getElementById("practice-rating-modal")

  if (!modal) return

  // Prevent closing the modal with Esc
  if (!modal.dataset.dismissLocked) {
    modal.addEventListener("cancel", (event) => {
      event.preventDefault()
    })

    modal.dataset.dismissLocked = "true"
  }

  if (!modal.open) {
    modal.showModal()
  }
}


document.addEventListener("turbo:load", openPracticeRatingModal)
document.addEventListener("DOMContentLoaded", openPracticeRatingModal)


// AI chat: keep the newest message in view, and show that the AI is
// thinking while the page waits for its reply. The form still posts
// normally, so everything works without JavaScript.
const scrollChatToEnd = () => {
  document.querySelectorAll("[data-chat-log]").forEach((log) => {
    log.scrollTop = log.scrollHeight
  })
}

const chatMessage = (role, author, text) => {
  const item = document.createElement("li")
  item.className = `conversation-message ${role}`
  const name = document.createElement("strong")
  name.textContent = author
  const body = document.createElement("p")
  body.textContent = text
  item.append(name, body)
  return item
}

document.addEventListener("submit", (event) => {
  const form = event.target
  if (!(form instanceof HTMLFormElement) || !form.hasAttribute("data-chat-form")) return

  const log = form.closest(".coach-body")?.querySelector("[data-chat-log]")
  const field = form.querySelector("textarea")
  const button = form.querySelector("[type=submit]")
  if (log && field?.value.trim()) {
    log.append(chatMessage("user", "You", field.value.trim()))
    const thinking = chatMessage("assistant thinking", form.dataset.chatThinking || "Thinking", "")
    thinking.setAttribute("role", "status")
    thinking.querySelector("p").innerHTML = '<span class="thinking-dots" aria-hidden="true"><span></span><span></span><span></span></span><span class="sr-only">Waiting for a reply</span>'
    log.append(thinking)
    log.scrollTop = log.scrollHeight
  }

  // Wait a tick so the browser has already built the form data.
  setTimeout(() => {
    // The message now shows in the chat, so empty the box. The browser has
    // already captured its text for the request.
    if (field) field.value = ""
    field?.setAttribute("readonly", "")
    if (button) {
      button.disabled = true
      button.value = "Thinking..."
    }
  })
})

// The Back button can restore a chat page mid-request, with the form still
// disabled. Reload it so the conversation and form are current.
window.addEventListener("pageshow", (event) => {
  if (event.persisted && document.querySelector("[data-chat-form] [type=submit]:disabled")) window.location.reload()
})


// Toasts close on their button and fade out on their own after a while.
const setUpToasts = () => {
  document.querySelectorAll("[data-toast]").forEach((toast) => {
    const close = () => toast.remove()
    toast.querySelector("[data-toast-close]")?.addEventListener("click", close)
    setTimeout(() => {
      if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) close()
      else toast.classList.add("toast-leaving")
    }, 8000)
    toast.addEventListener("animationend", (event) => {
      if (event.animationName === "toast-out") close()
    })
  })
}

const setUpChatPage = () => {
  scrollChatToEnd()
  setUpToasts()
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", setUpChatPage)
} else {
  setUpChatPage()
}

// Submission page: while the verdict is Pending, poll for it and reload
// the page when it arrives, so the member doesn't have to refresh. The
// Refresh result link still works without JavaScript.
const JUDGED_KEY = "code-coach:just-judged"
const POLL_START_MS = 1500
const POLL_MAX_MS = 10000
const POLL_GIVE_UP_MS = 15 * 60 * 1000

const remember = (key, value) => {
  try { value === null ? sessionStorage.removeItem(key) : sessionStorage.setItem(key, value) } catch {}
}
const recall = (key) => {
  try { return sessionStorage.getItem(key) } catch { return null }
}

const watchPendingResult = () => {
  const card = document.querySelector("[data-attempt-status-url]")
  if (!card) return

  card.querySelector("[data-live-result-hint]")?.removeAttribute("hidden")
  const startedAt = Date.now()
  let delay = POLL_START_MS

  const poll = async () => {
    try {
      const response = await fetch(card.dataset.attemptStatusUrl, { headers: { Accept: "application/json" }, cache: "no-store" })
      if (response.ok && !(await response.json()).pending) {
        remember(JUDGED_KEY, card.dataset.attemptId)
        window.location.reload()
        return
      }
    } catch {
      // A dropped request is retried on the next poll.
    }
    if (Date.now() - startedAt > POLL_GIVE_UP_MS) return
    delay = Math.min(delay * 1.5, POLL_MAX_MS)
    setTimeout(poll, delay)
  }
  setTimeout(poll, delay)
}

// Confetti for a passed coaching stage: two bursts from the bottom corners, drawn
// on a canvas that removes itself. Members who ask for reduced motion get none.
const CONFETTI_COLORS = [ "#c7b3ff", "#9ce9bf", "#ffd76a", "#ff9db0", "#8fd3ff", "#ffffff" ]
const CONFETTI_PIECES = 160
const CONFETTI_MS = 4500

const launchConfetti = () => {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

  const canvas = document.createElement("canvas")
  const context = canvas.getContext("2d")
  if (!context) return

  canvas.className = "confetti"
  canvas.setAttribute("aria-hidden", "true")
  canvas.width = window.innerWidth
  canvas.height = window.innerHeight
  // An open modal sits above the page, so the confetti has to be drawn inside it.
  const host = document.querySelector("dialog[open]") || document.body
  host.append(canvas)

  const between = (low, high) => low + Math.random() * (high - low)
  const pieces = Array.from({ length: CONFETTI_PIECES }, (_, index) => {
    const fromLeft = index % 2 === 0
    const angle = fromLeft ? between(-85, -30) : between(-150, -95)
    const speed = between(0.01, 0.024) * canvas.height
    return {
      x: fromLeft ? 0 : canvas.width,
      y: canvas.height,
      // Wide screens need a longer sideways throw to reach the middle.
      dx: Math.cos(angle * Math.PI / 180) * speed * Math.max(1, canvas.width / canvas.height * 0.7),
      dy: Math.sin(angle * Math.PI / 180) * speed,
      width: between(6, 12),
      height: between(4, 8),
      spin: between(0, Math.PI * 2),
      spinSpeed: between(-0.3, 0.3),
      color: CONFETTI_COLORS[index % CONFETTI_COLORS.length]
    }
  })

  const startedAt = performance.now()
  let lastFrameAt = startedAt
  const draw = (now) => {
    const elapsed = now - startedAt
    if (elapsed > CONFETTI_MS) return canvas.remove()

    // Speeds are per 1/60 s, so scale each step by the real frame time: the
    // confetti then moves the same on a 60 Hz and a 144 Hz display.
    const step = Math.min((now - lastFrameAt) / (1000 / 60), 3)
    lastFrameAt = now
    const drag = Math.pow(0.97, step)

    context.clearRect(0, 0, canvas.width, canvas.height)
    context.globalAlpha = Math.min(1, (CONFETTI_MS - elapsed) / 1000)
    pieces.forEach((piece) => {
      piece.dx *= drag
      piece.dy = piece.dy * drag + canvas.height * 0.00013 * step
      piece.x += piece.dx * step
      piece.y += piece.dy * step
      piece.spin += piece.spinSpeed * step
      context.save()
      context.translate(piece.x, piece.y)
      context.rotate(piece.spin)
      context.fillStyle = piece.color
      // Squashing the height makes the piece look like it is tumbling.
      context.fillRect(-piece.width / 2, -piece.height / 2, piece.width, piece.height * Math.cos(piece.spin * 2))
      context.restore()
    })
    requestAnimationFrame(draw)
  }
  requestAnimationFrame(draw)
}

// After the reload, highlight the verdict once.
const announceJudgedResult = () => {
  const card = document.querySelector(".result-card[data-attempt-id]")
  if (!card || recall(JUDGED_KEY) !== card.dataset.attemptId) return

  remember(JUDGED_KEY, null)
  card.classList.add("just-judged")
}

// The coach panel marks its step hint with stage-shine on the one page load
// right after the coach passes a stage; celebrate that with confetti.
const celebratePassedStage = () => {
  if (document.querySelector(".coach-step.stage-shine")) launchConfetti()
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", celebratePassedStage)
} else {
  celebratePassedStage()
}

const setUpSubmissionPage = () => {
  announceJudgedResult()
  watchPendingResult()
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", setUpSubmissionPage)
} else {
  setUpSubmissionPage()
}
