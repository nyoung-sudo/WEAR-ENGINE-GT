# WEAR ENGINE — Prototype 01

A small Godot 4 prototype inside the WEAR ENGINE fork. The floor, lighting, grid, and stylized character are generated from built-in primitives by GDScript; no paid assets or external downloads are required.

## Run

Open this folder in Godot 4.x:

`demos/wear_prototype/project.godot`

Then press **F6** to run the main scene or **F5** to run the project.

## Prototype features

- Large green ground slab with a matching `StaticBody3D` / `BoxShape3D` collision.
- Gravity and floor collision using Godot's physics engine.
- Code-built character using capsule, sphere, and box meshes.
- Third-person follow camera and simple directional lighting.
- Keyboard controls: **WASD / arrow keys** to move, **Space** to jump.

## Next

1. Add touch controls and test interaction on Android.
2. Improve procedural character proportions, face, limbs, and animation.
3. Add a simple world-building workflow.

## Free references

- [Godot 3D physics introduction](https://docs.godotengine.org/en/stable/tutorials/physics/physics_introduction.html)
- [CharacterBody3D class reference](https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html)
- [Procedural geometry with ArrayMesh](https://docs.godotengine.org/en/stable/tutorials/3d/procedural_geometry/index.html)
- [Godot Engine source and MIT license](https://github.com/godotengine/godot)

This prototype currently uses only built-in Godot primitive meshes and original code, so it does not depend on third-party art assets.
