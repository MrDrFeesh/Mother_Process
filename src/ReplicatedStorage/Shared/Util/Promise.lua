-- Shared.Util.Promise (placeholder)
local Promise = {}
function Promise.new(executor) executor(function() end, function() end) end
return Promise