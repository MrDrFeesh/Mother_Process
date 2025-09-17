-- Shared.Config.Balance
-- Balance.lua
-- Central numeric tuning table for the entire game.
-- Every adjustable value that affects pacing, difficulty, or feel lives here,
-- so designers can rebalance without touching service logic.
--
-- Usage:
-- • TimerService reads BaseMatchSeconds, LowTimeThreshold, TimerTickRate
--   to run the global countdown loop.
-- • TaskService uses EarlyTaskDuration, MidTaskDuration, EarlyTaskTimeBonus
--   to gate progress and reward time.
-- • AnchorService checks AnchorCount to decide win condition thresholds.
-- • CharacterService / CombatService reference M1Damage, StaminaRegen, RunSpeed
--   to apply character stat sheets.
--
-- These values are loaded on both server and client. All Services reference
-- them through require(ReplicatedStorage.Shared.Config.Balance).
-- Changing a number here changes behavior everywhere consistently.

local Balance = {
  BaseMatchSeconds = 600,  -- 10 minutes
  LowTimeThreshold = 60,
  TimerTickRate = 0.25,

  EarlyTaskDuration = 6,
  MidTaskDuration = 20,
  EarlyTaskTimeBonus = 30,

  AnchorCount = 2,

  M1Damage = 25,
  StaminaRegen = 15,
  RunSpeed = 20,
}
return Balance
