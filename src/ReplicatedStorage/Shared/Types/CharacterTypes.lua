-- Shared.Types.CharacterTypes
export type Stats = { hp: number, stamina: number, regen: number, walk: number, run: number, terrorRadius: number? }
export type AbilityDef = { id: string, slot: "M1"|"Q"|"E"|"R"|"T", cooldown: number, windup: number, linger: number, range: number?, hitbox: any? }
export type CharacterSheet = { role: "Killer"|"Survivor", stats: Stats, abilities: {AbilityDef} }
return {}