class_name Sculpture
extends Resource

## Compressed banks are baked in the editor, one catalog per world. No tessellation
## or asset decoding is done by the physics loop.
@export var meshes: Dictionary = {}

## For articulated models, each form is a list of [name, parent, pivot]
## written in parent order. Scenery and small creatures do not need a rig.
@export var forms:Array=[]
