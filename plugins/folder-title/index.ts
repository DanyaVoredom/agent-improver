import { Plugin } from "@opencode/plugin";
import { basename } from "node:path";

export default Plugin.define({
  id: "folder-title",
  async setup(ctx) {
    await ctx.session.hook("title", async (event) => {
      const session = await ctx.session.get({ sessionID: event.sessionID });
      const directory = session.location.directory.replace(/\/+$/, "");
      event.result = basename(directory) || directory;
    });
  },
});
