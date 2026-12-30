import { Plugin } from "@opencode/plugin";

export default Plugin.define({
  id: "no-worktree",
  async setup(ctx) {
    await ctx.tool.transform((editor) => {
      editor.remove("opencode_worktree_create");
      editor.remove("opencode_worktree_list");
      editor.remove("opencode_worktree_remove");
    });
  },
});
