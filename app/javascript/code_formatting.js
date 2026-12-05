(() => {
    // Each editor keeps its own undo and redo history
    const histories = new WeakMap()

    function connectToolbar(toolbar) {
        const editor = toolbar.closest("form")?.querySelector("textarea.code-editor")
        if (!editor || histories.has(toolbar)) return

        const menu = toolbar.querySelector("details")
        const undoButton = toolbar.querySelector("[data-undo-format]")
        const redoButton = toolbar.querySelector("[data-redo-format]")
        const undo = []
        const redo = []
        let current = editor.value

        function updateButtons() {
            undoButton.disabled = undo.length === 0
            redoButton.disabled = redo.length === 0
        }

        // Typing, deleting, or pasting creates one entry per input event
        editor.addEventListener("input", () => {
            if (editor.value === current) return

            undo.push(current)
            current = editor.value
            redo.length = 0
            updateButtons()
        })

        function restore(from, to) {
            if (from.length === 0) return

            to.push(current)
            current = from.pop()
            editor.value = current

            editor.dispatchEvent(new Event("input", { bubbles: true }))
            updateButtons()

        }

        undoButton.addEventListener("click", () => restore(undo, redo))
        redoButton.addEventListener("click", () => restore(redo, undo))

        // Keyboard shortcuts use the same history as the dropdown
        editor.addEventListener("keydown", (event) => {
            if (!(event.ctrlKey || event.metaKey) || event.altKey) return

            const key = event.key.toLowerCase()
            if (key !== "z" && key !== "y") return

            event.preventDefault()
            if (key === "y" || event.shiftKey) {
                restore(redo, undo)
            } else {
                restore(undo, redo)
            }
        })

        histories.set(toolbar, true)
        const formatButton = toolbar.querySelector("[data-format-code]")
        const status = toolbar.querySelector("[data-format-status]")
        const form = editor.form

        formatButton.disabled = false

        formatButton.addEventListener("click", async () => {
            const original = editor.value
            formatButton.disabled = true
            status.textContent = "Formatting…"

            try {
                const response = await fetch(formatButton.dataset.formatUrl, {
                    method: "POST",
                    headers: { Accept: "application/json" },
                    body: new FormData(form)
                })

                if (!response.ok) throw new Error("Formatting request failed")
                const result = await response.json()

                if (editor.value !== original) {
                    status.textContent = "You edited the draft. Click Reformat Code to try again."
                } else if (result.error) {
                    status.textContent = result.error
                } else if (editor.value === result.code) {
                    status.textContent = "Code is already formatted."
                } else {
                    editor.value = result.code
                    editor.dispatchEvent(new Event("input", { bubbles: true }))
                    status.textContent = "Code formatted."
                }
            } catch {
                status.textContent = "Could not format your code. Try again."
            } finally {
                formatButton.disabled = false
            }
        })

        updateButtons()
        toolbar.hidden = false
    }

    function initialize() {
        document.querySelectorAll("[data-format-controls]").forEach(connectToolbar)
    }

    function closeOutsideMenus(event) {
        document.querySelectorAll(".format-history[open]").forEach((menu) => {
            if (!menu.contains(event.target)) menu.open = false
        })
    }

    document.addEventListener("pointerdown", closeOutsideMenus)
    document.addEventListener("focusin", closeOutsideMenus)
    document.addEventListener("turbo:load", initialize)
    initialize()
})()