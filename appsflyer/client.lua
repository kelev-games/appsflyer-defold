-- Keep one owner for the process-wide native SDK and its callback.
local M = {}
local enabled = false

function M.is_supported()
    return appsflyer ~= nil
end

function M.set_enabled(value)
    assert(type(value) == "boolean", "measurement preference must be boolean")
    if not M.is_supported() then return false, "unsupported_platform" end
    if enabled == value then return true end

    if value then
        if sys.get_config_string("appsflyer.key", "") == "" then
            return false, "missing_dev_key"
        end
        if sys.get_sys_info().system_name == "iPhone OS"
            and not sys.get_config_string("appsflyer.apple_app_id", ""):match("^%d+$") then
            return false, "invalid_apple_app_id"
        end
        appsflyer.stop_sdk(false)
        appsflyer.start_sdk()
    else
        appsflyer.stop_sdk(true)
    end
    enabled = value
    return true
end

function M.log_event(name, values)
    if not M.is_supported() then return false, "unsupported_platform" end
    if not enabled then return false, "measurement_disabled" end
    appsflyer.log_event(name, values)
    return true
end

return M
