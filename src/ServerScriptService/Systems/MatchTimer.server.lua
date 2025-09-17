local RunService = game:GetService("RunService")
local DURATION = 360 -- seconds
local startedAt = os.time()

while true do
    if os.time() - startedAt >= DURATION then
        -- killer wins on timeout; tell MatchService to end the round
        local MatchService = require(script.Parent.Parent.Services.MatchService)
        if MatchService and MatchService.endMatch then
            MatchService:endMatch({ result = "KillerTimeoutWin" })
        else
            warn("MatchService not ready; ending by timeout.")
        end
        break
    end
    RunService.Heartbeat:Wait()
end
