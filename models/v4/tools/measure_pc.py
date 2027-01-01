"""Measure the outside rim of J1 from the Waveshare STEP file, in mm."""
import sys
import cadquery as cq

# ESP32-C6-LCD-1.47.stp, CREO export dated 2025-01-08. The mating face is at -Y.
model = cq.importers.importStep(sys.argv[1])
solids = model.solids().vals()
shell = min(solids, key=lambda a: a.BoundingBox().ymin)
board = max(solids, key=lambda a: a.BoundingBox().xlen)
nose = shell.BoundingBox().ymin
face = max((f for f in shell.Faces() if f.BoundingBox().ymax < nose + 1e-4),
           key=lambda f: f.Area())
b = face.BoundingBox()
radius = max(e.radius() for e in face.Edges() if e.geomType() == 'CIRCLE')
print(f'J1 outer rim {b.xlen:.3f} x {b.zlen:.3f}, R{radius:.3f} mm')
print(f'Projection beyond PCB {board.BoundingBox().ymin - nose:.3f} mm')
print(f'Axis below front of LCD {max(a.BoundingBox().zmax for a in solids) - (b.zmin+b.zmax)/2:.3f} mm')
for depth in (.02, .55, 1.0, 1.7):
    section = cq.Workplane("XZ", origin=(0, nose+depth, 0)).newObject([shell]).section().val()
    bb = section.BoundingBox()
    print(f'Depth {depth:.2f} mm: {bb.xlen:.3f} x {bb.zlen:.3f} mm')
