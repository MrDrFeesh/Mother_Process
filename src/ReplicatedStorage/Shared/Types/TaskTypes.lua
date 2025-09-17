-- Shared.Types.TaskTypes
export type Task = { id: string, kind: string, state: "Locked"|"Active"|"Completed"|"Failed", position: Vector3?, ownerId: Player?, progress: number?, config: {} }
export type Anchor = { id: string, position: Vector3?, isCleared: boolean }
return {}