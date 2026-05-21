# await_to_promise_all.nvim

Transform visually selected sequential JavaScript `await` statements into an
`await Promise.all(...)` statement.

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "aguraan/await_to_promise_all.nvim",
  keys = {
    { "<leader>pa", ":'<,'>AwaitToPromiseAll<CR>", mode = "v", desc = "Convert awaits to Promise.all" },
  },
  config = function()
    require("await_to_promise_all").setup()
  end,
}
```

## Usage

Select sequential `const ... = await ...;` statements in visual mode:

```js
const user = await fetchUser();
const posts = await fetchPosts(user.id);
```

Then run:

```vim
:'<,'>AwaitToPromiseAll
```

Or use the lazy.nvim example keymap from visual mode:

```vim
<leader>pa
```

The selection is replaced with:

```js
const [user, posts] = await Promise.all([
  fetchUser(),
  fetchPosts(user.id),
]);
```

You can also select bare await statements:

```js
await refresh();
await sendNotification();
```

The selection is replaced with:

```js
await Promise.all([
  refresh(),
  sendNotification(),
]);
```
