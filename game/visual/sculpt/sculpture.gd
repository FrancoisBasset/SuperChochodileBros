class_name Sculpture
extends Resource

## Compressed banks are baked in the editor, one catalog per world. No tessellation
## or asset decoding is done by the physics loop.
@export var meshes: Dictionary = {}
