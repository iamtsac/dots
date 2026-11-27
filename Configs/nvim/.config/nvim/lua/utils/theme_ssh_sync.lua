-- theme_ssh_sync.lua
-- Syncs generated theme files (yazi, etc.) to SSH hosts that have
-- passwordless (key-based) access set up, using BatchMode to detect it.
-- Call M.sync() at the end of your apply_theme() function.

local M = {}

-- === CONFIG ===============================================================
-- List of generated theme files (absolute paths, local machine).
-- These are copied to the *same relative path under $HOME* on the remote.
M.theme_files = {
  vim.fn.expand("~/.config/yazi/theme.toml"),
  vim.fn.expand("~/.config/ghostty/themes/current_theme.lua"),
  vim.fn.expand("~/.config/fish/conf.d/theme.fish"),
}

-- Skip these Host entries from ~/.ssh/config (wildcards, aliases you don't
-- want auto-synced, etc.)
M.ignore_hosts = {
  ["*"] = true,
  ["github.com"] = true,
  ["gitlab.com"] = true,
}

-- Timeout (seconds) for the BatchMode connectivity probe.
M.connect_timeout = 3
-- =========================================================================

local function get_ssh_hosts()
  local hosts = {}
  local config_path = vim.fn.expand("~/.ssh/config")

  if vim.fn.filereadable(config_path) == 0 then
    return hosts
  end

  for line in io.lines(config_path) do
    local trimmed = line:match("^%s*(.-)%s*$")
    local host_line = trimmed:match("^[Hh][Oo][Ss][Tt]%s+(.+)$")
    if host_line then
      for alias in host_line:gmatch("%S+") do
        if not alias:find("[*?]") and not M.ignore_hosts[alias] then
          table.insert(hosts, alias)
        end
      end
    end
  end

  return hosts
end

-- Check whether a host is reachable with key-based (passwordless) auth.
-- Uses BatchMode=yes so it fails instantly instead of prompting.
local function has_passwordless_access(host, callback)
  vim.system(
    {
      "ssh",
      "-o", "BatchMode=yes",
      "-o", "ConnectTimeout=" .. tostring(M.connect_timeout),
      "-o", "StrictHostKeyChecking=accept-new",
      host,
      "true",
    },
    { text = true },
    function(result)
      vim.schedule(function()
        callback(result.code == 0)
      end)
    end
  )
end

-- Given a local absolute path, return the path relative to $HOME
local function relative_to_home(filepath)
  local home = vim.fn.expand("~")
  return filepath:sub(#home + 2)
end

-- Check whether the *parent directory* of `rel_path` already exists on
-- `host`. We use this as a signal that the remote machine actually has
-- that app configured rather than blindly
-- creating a fresh config tree on a machine that never had one.
local function remote_dir_exists(host, rel_path, callback)
  local rel_dir = vim.fn.fnamemodify(rel_path, ":h") -- strip filename
  vim.system(
    {
      "ssh",
      "-o", "BatchMode=yes",
      "-o", "ConnectTimeout=" .. tostring(M.connect_timeout),
      host,
      "test -d " .. vim.fn.shellescape(rel_dir),
    },
    { text = true },
    function(result)
      vim.schedule(function()
        callback(result.code == 0)
      end)
    end
  )
end

-- rsync the configured theme files to a given host, but only for files
-- whose remote parent directory already exists 
-- Skips files where the remote dir is missing.
local function sync_files_to_host(host)
  for _, filepath in ipairs(M.theme_files) do
    if vim.fn.filereadable(filepath) == 1 then
      local rel = relative_to_home(filepath)
      local remote_target = host .. ":" .. rel

      remote_dir_exists(host, rel, function(dir_ok)
        if not dir_ok then
          return
        end

        vim.system(
          { "rsync", "-az", filepath, remote_target },
          { text = true },
          function(result)
            vim.schedule(function()
              if result.code == 0 then
                vim.notify(
                  string.format("[theme_sync] synced %s -> %s", vim.fn.fnamemodify(filepath, ":t"), host),
                  vim.log.levels.INFO
                )
              else
                vim.notify(
                  string.format("[theme_sync] failed to sync to %s: %s", host, result.stderr or "unknown error"),
                  vim.log.levels.WARN
                )
              end
            end)
          end
        )
      end)
    end
  end
end

function M.sync()
  -- Bail early if there's nothing to sync.
  local any_exist = false
  for _, filepath in ipairs(M.theme_files) do
    if vim.fn.filereadable(filepath) == 1 then
      any_exist = true
      break
    end
  end
  if not any_exist then
    return
  end

  local hosts = get_ssh_hosts()
  if #hosts == 0 then
    return
  end

  for _, host in ipairs(hosts) do
    has_passwordless_access(host, function(ok)
      if ok then
        sync_files_to_host(host)
      end
      -- silently skip hosts that need a password / are unreachable
    end)
  end
end

-- Prints a per-host report: passwordless access (yes/no), and for each
-- theme file, whether its remote parent dir exists (i.e. would be synced).
-- Runs entirely async and reports results as they come in via vim.notify,
-- then prints a final summary once everything has responded.
function M.status()
  local hosts = get_ssh_hosts()
  if #hosts == 0 then
    vim.notify("[theme_sync] no hosts found in ~/.ssh/config", vim.log.levels.WARN)
    return
  end

  vim.notify(string.format("[theme_sync] checking %d host(s)...", #hosts), vim.log.levels.INFO)

  local pending = #hosts
  local lines = {}

  local function maybe_finish()
    pending = pending - 1
    if pending == 0 then
      vim.schedule(function()
        table.sort(lines)
        local report = table.concat(lines, "\n")
        vim.notify("[theme_sync] status:\n" .. report, vim.log.levels.INFO)
      end)
    end
  end

  for _, host in ipairs(hosts) do
    has_passwordless_access(host, function(access_ok)
      if not access_ok then
        table.insert(lines, string.format("  %-20s no passwordless access", host))
        maybe_finish()
        return
      end

      -- Check each theme file's remote dir in parallel, collect results.
      local file_pending = #M.theme_files
      local file_results = {}

      if file_pending == 0 then
        table.insert(lines, string.format("  %-20s passwordless OK (no theme files configured)", host))
        maybe_finish()
        return
      end

      for _, filepath in ipairs(M.theme_files) do
        local rel = relative_to_home(filepath)
        local exists_locally = vim.fn.filereadable(filepath) == 1

        if not exists_locally then
          table.insert(file_results, string.format("%s: not generated locally", vim.fn.fnamemodify(filepath, ":t")))
          file_pending = file_pending - 1
          if file_pending == 0 then
            table.insert(
              lines,
              string.format("  %-20s passwordless OK | %s", host, table.concat(file_results, "; "))
            )
            maybe_finish()
          end
        else
          remote_dir_exists(host, rel, function(dir_ok)
            table.insert(
              file_results,
              string.format("%s: %s", vim.fn.fnamemodify(filepath, ":t"), dir_ok and "will sync" or "remote dir missing, skipped")
            )
            file_pending = file_pending - 1
            if file_pending == 0 then
              table.insert(
                lines,
                string.format("  %-20s passwordless OK | %s", host, table.concat(file_results, "; "))
              )
              maybe_finish()
            end
          end)
        end
      end
    end)
  end
end

vim.api.nvim_create_user_command("ThemeSyncStatus", function()
  M.status()
end, { desc = "Show per-host theme sync status (SSH access + which files would sync)" })

return M
