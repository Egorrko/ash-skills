import { describe, expect, it } from "vitest";
import { cn } from "./utils";

describe("cn", () => {
  it("joins classes, skips empty ones and lets the later Tailwind class win", () => {
    expect(cn("px-2 text-sm", undefined, "px-4")).toBe("text-sm px-4");
  });

  it("knows the control heights of the kit", () => {
    expect(cn("h-control", "h-auto")).toBe("h-auto");
  });
});
