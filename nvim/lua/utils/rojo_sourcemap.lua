local M = {}

M.job_id = nil

local function find_root_with_project_json()
  local dir = vim.fn.expand '%:p:h'
  while dir and dir ~= '' and dir ~= '/' do
    local candidate = dir .. '/default.project.json'
    if vim.fn.filereadable(candidate) == 1 then
      return dir, candidate
    end
    local parent = vim.fn.fnamemodify(dir, ':h')
    if parent == dir then
      break
    end
    dir = parent
  end
end

function M.start()
  if M.job_id and vim.fn.jobwait({ M.job_id }, 0)[1] == -1 then
    return
  end

  local root, project = find_root_with_project_json()
  if not root then
    return
  end

  if vim.fn.executable 'rojo' ~= 1 then
    vim.notify("rojo not found in PATH (can't generate sourcemap.json)", vim.log.levels.WARN)
    return
  end

  -- Run: rojo sourcemap --watch default.project.json --output sourcemap.json
  M.job_id = vim.fn.jobstart({ 'rojo', 'sourcemap', '--watch', project, '--output', root .. '/sourcemap.json' }, {
    cwd = root,
    stdout_buffered = true,
    stderr_buffered = true,
    on_stderr = function(_, data)
      if data and #data > 0 then
        local msg = table.concat(data, '\n'):gsub('%s+$', '')
        if msg ~= '' then
          vim.schedule(function()
            vim.notify(msg, vim.log.levels.WARN)
          end)
        end
      end
    end,
  })

  if M.job_id > 0 then
    vim.notify('Rojo sourcemap watcher started (' .. root .. '/sourcemap.json)', vim.log.levels.INFO)
  end
end

function M.stop()
  if M.job_id and vim.fn.jobwait({ M.job_id }, 0)[1] == -1 then
    vim.fn.jobstop(M.job_id)
    vim.notify('Rojo sourcemap watcher stopped', vim.log.levels.INFO)
  end
  M.job_id = nil
end

return M
