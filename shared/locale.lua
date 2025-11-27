-- ============================================
-- More exclusive content you will find here:
-- Cleaned and working - hot scripts and more.
--
-- https://unlocknow.net/releases
-- https://discord.gg/unlocknoww
-- ============================================



local localeStrings = {}
local function loadLocale(resourceName, filePath)
    local fileContent = LoadResourceFile(resourceName, filePath)
    if not fileContent then
        print(string.format("Error: Could not load file '%s' from resource '%s'", filePath, resourceName))
        return
    end
    local success, data = pcall(json.decode, fileContent)
    if not success or not data then
        print(string.format("Error: Could not parse JSON from file '%s' in resource '%s'", filePath, resourceName))
        return
    end
    for key, value in pairs(data) do
        localeStrings[key] = value
    end
end
function L(key, placeholders)
    local keys = {}
    for part in string.gmatch(key, "[^%.]+") do
        table.insert(keys, part)
    end
    local current = localeStrings
    for _, part in ipairs(keys) do
        current = current[part]
        if not current then
            return "[MISSING_LOCALE] " .. key
        end
    end
    if type(current) == "string" and placeholders then
        return string.gsub(current, "{{%s*(%w+)%s*}}", function(placeholderKey)
            return placeholders[placeholderKey] or "{{" .. placeholderKey .. "}}"
        end)
    end
    return current
end
local resource = GetCurrentResourceName()
local localeFile = string.format("locales/%s.json", Config.locale or 'en')
loadLocale(resource, localeFile)