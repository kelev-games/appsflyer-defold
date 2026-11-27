local client = require "appsflyer.client"
local function rejected(reason, ok, actual)
    assert(ok == false and actual == reason, tostring(actual))
end

rejected("unsupported_platform", client.set_enabled(true))
rejected("unsupported_platform", client.log_event("ignored"))

local key, app_id, platform = "", "", "Android"
sys = {
    get_config_string = function(name)
        if name == "appsflyer.key" then return key end
        return app_id
    end,
    get_sys_info = function() return { system_name = platform } end,
}
local calls = {}
appsflyer = {
    stop_sdk = function(stop) table.insert(calls, stop and "stop" or "resume") end,
    start_sdk = function() table.insert(calls, "start") end,
    log_event = function(name, values)
        assert(name == "level_clear" and values.level == 3)
        table.insert(calls, "event")
    end,
}
assert(not pcall(client.set_enabled, 1))
assert(client.set_enabled(false))
rejected("measurement_disabled", client.log_event("ignored"))
rejected("missing_dev_key", client.set_enabled(true))
key, platform = "test", "iPhone OS"
app_id = "id123"
rejected("invalid_apple_app_id", client.set_enabled(true))
assert(#calls == 0)
app_id = "123"
assert(client.set_enabled(true))
assert(client.set_enabled(true))
assert(client.log_event("level_clear", { level = 3 }))
assert(client.set_enabled(false))
assert(client.set_enabled(false))
rejected("measurement_disabled", client.log_event("ignored"))
platform, app_id = "Android", ""
assert(client.set_enabled(true))
assert(table.concat(calls, ",") == "resume,start,event,stop,resume,start")
print("AppsFlyer Lua client tests passed")
