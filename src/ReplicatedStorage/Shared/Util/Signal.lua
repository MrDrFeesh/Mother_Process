-- Shared.Util.Signal (placeholder)
local Signal = {}; Signal.__index = Signal
function Signal.new() return setmetatable({listeners = {}}, Signal) end
function Signal:Connect(fn) table.insert(self.listeners, fn); return {Disconnect=function() end} end
function Signal:Fire(...) for _,fn in ipairs(self.listeners) do fn(...) end end
return Signal