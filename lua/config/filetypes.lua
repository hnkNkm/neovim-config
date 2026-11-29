-- Custom filetype settings: only what built-in detection does not cover
-- (.env/.env.* use the native "env" filetype, so shfmt never touches them).
vim.filetype.add({
  extension = {
    mdx = "markdown.mdx",
    template = "template",
  },
})
