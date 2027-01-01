"""Generate the self-contained WebGL viewer from nominal installed geometry."""
import base64
import json
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
import trimesh as tm

from validate import ROOT, from_scad

# Name, material, exploded offset and number of disconnected solids.
PARTS = [
    ('lid_screws', 'c5d3dd', 135, 4),
    ('front', 'eee8d8', 0, 1), ('back', '293e4e', 110, 1),
    ('seated_button', 'ff6021', 10, 1), ('seated_socket', '324451', 24, 1),
    ('seated_strap', '2b3a43', 61, 1), ('rails', '304858', 55, 2),
    ('screw_heads', 'aebcc6', 68, 6), ('display', '132639', 33, 2),
    ('mic', '243549', 28, 1), ('switch_body', '26537a', 42, 1),
    ('charger', '138464', 32, 2), ('jst', 'dadfe1', 34, 1), ('battery', 'a3b2bd', 89, 1),
]

# Decorative metal shells and tongues for the nominal modules only.
DETAILS = [
    ((31, -12.884, 8.92), (7.53, 8.8, 3.2), 'c2c8c9', 33),
    ((30.1, 8.35, 8.65), (6.6, 7.78, 2.9), 'c2c8c9', 32),
    ((-24, -12.9, 4.6), (4.1, 3.6, 1.7), 'c1cfce', 28),
    ((34.82, -12.884, 8.92), (.12, 8.32, 2.52), '152330', 33),
    ((33.41, 8.35, 8.65), (.12, 7.15, 2.4), '152330', 32),
    ((34.91, -12.884, 8.92), (.15, 6.37, .64), 'c2c8c9', 33),
    ((33.51, 8.35, 8.65), (.1, 6.37, .64), 'c2c8c9', 32),
]


def generate(folder):
    data = []

    def put(name, color, level, mesh):
        # Quantize to 0.002 mm to keep the offline viewer compact.
        points = np.rint(mesh.triangles.reshape((-1, 3)) * 500)
        assert np.max(np.abs(points)) < 32768
        payload = base64.b64encode(points.astype('<i2').tobytes()).decode()
        data.append([name, color, level, payload])

    for name, color, level, count in PARTS:
        if name in ('front', 'back'):
            path = ROOT / 'stl' / (name + '.stl')
        else:
            path = folder / (name + '.stl')
            if not path.exists():
                from_scad(folder, name, name + '();', count)
        mesh = tm.load_mesh(path)
        if name == 'back':
            mesh.apply_transform(np.diag([1, -1, -1, 1]))
            mesh.apply_translation([0, 0, 23])
        put(name, color, level, mesh)
    for position, size, color, level in DETAILS:
        put('component', color, level, tm.creation.box(extents=size).apply_translation(position))
    for side in (-1, 1):
        mesh = tm.load_mesh(ROOT / 'stl/foot.stl')
        mesh.apply_transform(tm.transformations.euler_matrix(np.pi/2, 0, np.pi/2))
        angle = np.radians(25)
        mesh.apply_translation([side*14-5, -31*np.sin(angle), -4-23.7*np.sin(angle)-31*np.cos(angle)])
        mesh.apply_transform(tm.transformations.euler_matrix(np.radians(115), 0, 0))
        put('foot', '1e3649', 0, mesh)
    mesh = tm.load_mesh(ROOT / 'stl/guard.stl')
    mesh.apply_transform(tm.transformations.euler_matrix(np.pi/2, 0, np.pi/2))
    mesh.apply_translation([-34, 31, -5.2])
    put('guard', '23384c', 0, mesh)
    template = Path(__file__).with_name('viewer.html.in').read_text(encoding='utf-8')
    (ROOT / 'tuner-3D.html').write_text(template.replace('MESHES', json.dumps(data)), encoding='utf-8')


if __name__ == '__main__':
    with TemporaryDirectory() as temp:
        generate(Path(temp))
