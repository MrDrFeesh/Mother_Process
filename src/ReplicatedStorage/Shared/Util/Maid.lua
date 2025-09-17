-- Shared.Util.Maid (placeholder)
local Maid = {}; Maid.__index = Maid
function Maid.new() return setmetatable({tasks = {}}, Maid) end
function Maid:GiveTask(t) table.insert(self.tasks, t) end
function Maid:DoCleaning() for _,t in ipairs(self.tasks) do pcall(function() t:Disconnect() end) end self.tasks = {} end
return Maid