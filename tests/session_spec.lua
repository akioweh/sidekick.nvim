---@module 'luassert'

local Config = require("sidekick.config")
local Session = require("sidekick.cli.session")
local Watch = require("sidekick.cli.watch")

local function external(id)
  return {
    id = id,
    tool = { name = "test" },
    cwd = vim.uv.cwd(),
    started = true,
    external = true,
    is_running = function()
      return true
    end,
    attach = function() end,
    detach = function() end,
  }
end

describe("session file watcher", function()
  local first, second, watch

  before_each(function()
    watch = Config.cli.watch
    first, second = external("test-first"), external("test-second")
  end)

  after_each(function()
    Session.detach(first)
    Session.detach(second)
    Config.cli.watch = watch
  end)

  it("watches until the last session detaches", function()
    Config.cli.watch = true
    Session.attach(first)
    assert.is_true(Watch.enabled)

    Session.attach(second)
    Session.detach(first)
    assert.is_true(Watch.enabled)

    Session.detach(second)
    assert.is_false(Watch.enabled)
  end)

  it("respects the watch option", function()
    Config.cli.watch = false
    Session.attach(first)
    assert.is_false(Watch.enabled)
  end)
end)
