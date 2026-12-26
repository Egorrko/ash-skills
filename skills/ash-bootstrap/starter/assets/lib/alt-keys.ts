/**
 * A menu or a list opens from its button by the arrows and Enter, and reka-ui looks at no modifier:
 * Alt with them is a key of the screen, and it was taken away. The key goes round the button.
 */
export function passAlt(event: KeyboardEvent) {
  const around = event.currentTarget instanceof Element && event.currentTarget.parentElement
  if (!event.altKey || !around) return
  event.stopImmediatePropagation()
  if (!around.dispatchEvent(new KeyboardEvent(event.type, event))) event.preventDefault()
}
