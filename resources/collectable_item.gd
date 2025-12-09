class_name CollectableItem extends Resource

@export var item_name: String = "Collectable Item"
@export var item_type: GEnum.CollectableType = GEnum.CollectableType.COIN
@export var power_up_duration: float = 10.0
@export var item_value: int = 0
@export var item_texture: AtlasTexture
@export var grid_position: Vector2i = Vector2i.ZERO
