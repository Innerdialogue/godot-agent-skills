class_name EnemyStats
extends Resource

## Shared configuration for an enemy type. Treat as read-only at runtime;
## duplicate() it first if an instance needs to change its own copy.

@export var max_health: int = 10
@export var speed: float = 80.0
@export var points: int = 5
