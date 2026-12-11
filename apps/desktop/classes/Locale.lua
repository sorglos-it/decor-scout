-- ============================================================
-- housing-vendors / classes/Locale.lua
-- Text lookup. lang\enUS.lua always loads; every other language file
-- checks the client language itself and, if it matches, overwrites
-- what it translates. A key one translation lacks keeps its English text.
-- ============================================================
local _, ns = ...

local texts = {}

-- A key no file knows shows its own name: visible, and never an error.
ns.L = setmetatable(texts, {
    __index = function(_, key) return tostring(key) end,
})

---@param list table  [KEY] = "text"
function ns.AddTexts(list)
    for key, text in pairs(list) do
        texts[key] = text
    end
end
