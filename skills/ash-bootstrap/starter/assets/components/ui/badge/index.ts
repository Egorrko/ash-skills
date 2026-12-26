import type { VariantProps } from "class-variance-authority"
import { cva } from "class-variance-authority"

export { default as Badge } from "./Badge.vue"

export const badgeVariants = cva(
  "inline-flex items-center justify-center rounded-badge px-2 py-0.5 text-xs font-medium w-fit whitespace-nowrap shrink-0 [&>svg]:size-3 gap-1 [&>svg]:pointer-events-none focus-visible:border-ring focus-visible:ring-ring/50 focus-visible:ring-3 aria-invalid:ring-destructive/20 dark:aria-invalid:ring-destructive/40 aria-invalid:border-destructive transition-[color,box-shadow] overflow-hidden",
  {
    variants: {
      variant: {
        default:
          "badge-tone [--tone:var(--primary)] [--tone-on:var(--primary-foreground)] [--tone-text:var(--primary)] [a&]:hover:opacity-80",
        secondary:
          "badge-tone [--tone:var(--secondary)] [--tone-on:var(--secondary-foreground)] [--tone-text:var(--secondary-foreground)] [a&]:hover:opacity-80",
        destructive:
          "badge-tone [--tone:var(--destructive)] [--tone-on:var(--destructive-foreground)] [--tone-text:var(--destructive)] [a&]:hover:opacity-80",
        success:
          "badge-tone [--tone:var(--success)] [--tone-on:var(--success-foreground)] [--tone-text:var(--success)] [a&]:hover:opacity-80",
        warning:
          "badge-tone [--tone:var(--warning)] [--tone-on:var(--warning-foreground)] [--tone-text:var(--warning)] [a&]:hover:opacity-80",
        outline:
          "border text-foreground [a&]:hover:bg-accent [a&]:hover:text-accent-foreground",
      },
    },
    defaultVariants: {
      variant: "default",
    },
  },
)
export type BadgeVariants = VariantProps<typeof badgeVariants>
