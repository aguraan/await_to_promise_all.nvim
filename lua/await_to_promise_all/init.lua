local M = {}

local function get_indent_unit()
	if not vim.bo.expandtab then
		return "\t"
	end

	local shiftwidth = vim.bo.shiftwidth
	if shiftwidth == 0 then
		shiftwidth = vim.bo.tabstop
	end

	return string.rep(" ", shiftwidth)
end

-- Function to transform sequential await promises into parallel using Promise.all
local function await_to_promise_all(start_line, end_line)
	local selected_lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

	local names = {}
	local promises = {}
	local indent = selected_lines[1] and selected_lines[1]:match("^(%s*)") or ""
	local inner_indent = indent .. get_indent_unit()
	local has_assignments = false
	local has_bare_awaits = false

	for _, line in ipairs(selected_lines) do
		local var_name, promise = line:match("^%s*const%s+(.+)%s*=%s*await%s+(.+)%s*;?%s*$")
		if not var_name or not promise then
			promise = line:match("^%s*await%s+(.+)%s*;?%s*$")
			if not promise then
				vim.notify(
					"AwaitToPromiseAll: selected lines must be `const name = await promise;` or `await promise;` statements",
					vim.log.levels.ERROR
				)
				return
			end
			has_bare_awaits = true
		else
			has_assignments = true
			var_name = var_name:gsub("^%s*(.-)%s*$", "%1")
			table.insert(names, var_name)
		end

		promise = promise:gsub(";%s*$", "")
		table.insert(promises, promise)
	end

	if has_assignments and has_bare_awaits then
		vim.notify(
			"AwaitToPromiseAll: select either assignment awaits or bare awaits, not both",
			vim.log.levels.ERROR
		)
		return
	end

	if #promises > 0 then
		local promise_all_replacement = {}
		if has_assignments then
			table.insert(promise_all_replacement, indent .. "const [" .. vim.fn.join(names, ", ") .. "] = await Promise.all([")
		else
			table.insert(promise_all_replacement, indent .. "await Promise.all([")
		end
		for _, promise in ipairs(promises) do
			table.insert(promise_all_replacement, inner_indent .. promise .. ",")
		end
		table.insert(promise_all_replacement, indent .. "]);")

		-- Update the buffer with the new content
		vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, promise_all_replacement)
	else
		vim.notify("AwaitToPromiseAll: no sequential await promises found", vim.log.levels.WARN)
	end
end

local function setup_user_commands()
	vim.api.nvim_create_user_command("AwaitToPromiseAll", function(opts)
		await_to_promise_all(opts.line1, opts.line2)
	end, { desc = "Transform sequential await to Promise.all", range = true })
end

M.setup = function()
	setup_user_commands()
end

M.await_to_promise_all = await_to_promise_all

return M
