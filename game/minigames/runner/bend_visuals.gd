extends Node
## Runs after physics, spawning and animations. Only visual branches are shifted;
## entity roots, collision shapes and AnimationPlayer-relative paths stay intact.

var _entries: Dictionary = {}


func _ready() -> void:
	process_priority = 100


func _process(_delta: float) -> void:
	get_parent().update_bend_visuals()


func apply(spawner: Node3D, bend: RunnerBend) -> void:
	_collect(spawner, spawner)
	for id in _entries.keys():
		var entry: Dictionary = _entries[id]
		var node = entry.node.get_ref()
		var entity = entry.entity.get_ref()
		if node == null or entity == null or not node.is_inside_tree():
			_entries.erase(id)
			continue
		# Recompute from the rest origin, never from last frame's bent position.
		# Keep the basis: animations inside the imported drone still run normally.
		var rest: Vector3 = entry.rest
		if bend.scale == 0.0:
			node.position = rest
		else:
			var shift := bend.offset(entity.global_position, bend.cam_z)
			node.position = rest + node.get_parent_node_3d().global_basis.inverse() * shift


func _collect(node: Node, entity: Node3D) -> void:
	for child in node.get_children():
		if not child is Node3D:
			continue
		var id := child.get_instance_id()
		if _entries.has(id):
			continue
		# A whole unscripted visual branch (including the drone model's skeleton
		# and animation player) can move rigidly without touching its internals.
		if _visual_count(child) > 0:
			_entries[id] = {"node": weakref(child), "entity": weakref(entity), "rest": child.position}
		else:
			_collect(child, child if child.get_script() != null or child is Area3D else entity)


func _visual_count(node: Node) -> int:
	if node is CollisionObject3D or node is CollisionShape3D or node.get_script() != null:
		return -1
	var count := 1 if node is GeometryInstance3D or node is Light3D else 0
	for child in node.get_children():
		var child_count := _visual_count(child)
		if child_count < 0:
			return -1
		count += child_count
	return count
