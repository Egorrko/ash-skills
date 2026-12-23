// Written by ash_live_vue on `mix compile`. Do not edit.
// The acts of AppTemplateWeb.VueDemoLive.
import type { ScreenSpec } from "./screen"

export type VueDemoLiveActs = {
  add_todo: { input: { text: string }; data: { id: string } }
  complete_todo: { input: { id: string; completed?: boolean }; data: { id: string }; fields: "completed" }
  delete_todo: { input: { id: string }; data: null }
}
export type VueDemoLiveState = Record<string, never>

export const vueDemoLive: ScreenSpec<VueDemoLiveActs, VueDemoLiveState> = {
  name: "VueDemoLive",
  acts: {
    add_todo: { form: { "text": { "allow_empty": false, "count": "codepoints", "max_length": 50, "nullable": false, "required": true, "trim": true, "type": "string" } } },
    complete_todo: { instant: "update", partial: true, fields: ["completed"], form: { "completed": { "nullable": false, "required": false, "type": "boolean" } } },
    delete_todo: { instant: "destroy", form: {  } },
  },
}
