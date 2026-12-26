import type { ClassValue } from 'clsx'
import { clsx } from 'clsx'
import { extendTailwindMerge } from 'tailwind-merge'

// the names of css/tokens.css, so that a later class replaces h-control as it does h-9
const twMerge = extendTailwindMerge({
  extend: { theme: { spacing: ['control-xs', 'control-sm', 'control', 'control-lg', 'touch'], radius: ['control', 'badge'], shadow: ['control'] } },
})

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
