"""Check the nominal OpenSCAD assembly, its moving cap and exported print meshes."""
from itertools import combinations
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory

import manifold3d as md
import numpy as np
import trimesh

ROOT = Path(__file__).resolve().parents[1]
PARTS = ('front', 'back', 'button', 'strap', 'socket', 'rail', 'coupon', 'foot', 'guard', 'carrier', 'ports', 'plate')


def solid(path, n=1):
    mesh = trimesh.load_mesh(path)
    assert mesh.is_volume, f'Open or inverted mesh: {path}'
    m = md.Manifold(md.Mesh(vert_properties=np.asarray(mesh.vertices, dtype=np.float32),
                            tri_verts=np.asarray(mesh.faces, dtype=np.uint32)))
    assert m.status() == md.Error.NoError, (path, m.status())
    assert len(m.decompose()) == n, (path, 'component count')
    return m


def from_scad(folder, name, statement, n=1):
    src = folder / (name + '.scad')
    src.write_text(f'use <{ROOT / "tuner.scad"}>\n{statement}\n')
    out = src.with_suffix('.stl')
    run(['openscad', '--hardwarnings', '--export-format', 'binstl',
         '-o', str(out), str(src)], check=True, capture_output=True)
    return solid(out, n)


def check(pairs):
    tested = 0
    for (a, x), (b, y) in pairs:
        overlap = x ^ y
        assert overlap.volume() < 0.0001, (a, b, overlap.volume(), overlap.bounding_box())
        tested += 1
    return tested


def main(folder):
    printed = {}
    for name in PARTS:
        m = printed[name] = solid(ROOT / 'stl' / (name + '.stl'), 7 if name == 'plate' else 1)
        assert abs(m.bounding_box()[2]) < 0.001
        print(name, round(m.volume(), 2), 'mm3', flush=True)
    assert np.allclose(printed['front'].bounding_box(), [-35, -31, 0, 35, 31, 13.8])
    assert np.allclose(printed['back'].bounding_box(), [-35, -31, 0, 35, 31, 10.2])
    plate = printed['plate']
    bom = ['front', 'back', 'strap', 'socket', 'button', 'rail', 'carrier']
    volumes = sorted(printed[name].volume() for name in bom)
    assert np.allclose(volumes, sorted(m.volume() for m in plate.decompose()), atol=.05)
    mf = trimesh.load_scene(ROOT / "tuner.3mf").dump()
    assert len(mf) == 7 and all(obj.is_volume for obj in mf)
    assert np.allclose(volumes, sorted(obj.volume for obj in mf), atol=.05)
    for a, b in combinations(mf, 2):
        assert np.any(a.bounds[1] < b.bounds[0]) or np.any(b.bounds[1] < a.bounds[0])
    fixed = {'front': printed['front'], 'back': printed['back'].rotate((180, 0, 0)).translate((0, 0, 23))}
    for name, count in [('display', 2), ('charger', 2), ('battery', 1),
                        ('mic', 1), ('jst', 1), ('screw_heads', 6), ('upper_installed', 1),
                        ('carrier_installed', 1), ('seated_strap', 1), ('seated_socket', 1)]:
        fixed[name] = from_scad(folder, name, name + '();', count)
    for name, output in [('seated_strap', 'strap'), ('seated_socket', 'socket'), ('upper_installed', 'rail'), ('carrier_installed', 'carrier')]:
        assert np.isclose(fixed[name].volume(), printed[output].volume() * bom.count(output), atol=.05)
    total = check(combinations(fixed.items(), 2))
    # Test the exported parts, independently of the OpenSCAD point list.
    # A full-size shank must fit the lid, while only its pilot fits the face.
    screws = from_scad(folder, 'lid_screws', 'lid_screws();', 4)
    assert np.allclose(screws.bounding_box(), [-33, -29, 4.85, 33, 29, 22.4])
    total += check([(('lid screws', screws), (k, m)) for k, m in fixed.items() if k != 'front'])
    for x in (-31, 31):
        for y in (-27, 27):
            def gauge(radius, z, height):
                return md.Manifold.cylinder(height, radius, radius, 48).translate((x, y, z))

            total += check([
                (('pilot', gauge(.82, 3.25, 10.6)), ('front', fixed['front'])),
                (('through', gauge(1.2, 12.8, 10.2)), ('back', fixed['back'])),
                (('head', gauge(2.28, 20.86, 2.14)), ('back', fixed['back'])),
            ])
            # Continuous plastic around pilot and under screw head.
            for part, z, h, ro, ri in [('front', 3.25, 9.5, 1.98, .86),
                                       ('back', 14.1, 6.7, 2.22, 1.27)]:
                ring = gauge(ro, z, h) - gauge(ri, z, h)
                assert (ring - fixed[part]).volume() < .0001, (x, y, part)
    # Probe the gap between the power board and the closest post.
    clearance = md.Manifold.cube((4.0, .54, 7.8)).translate((28.9, 23.53, 4))
    total += check([(('below PCB', clearance), (k, fixed[k])) for k in ('front', 'charger')])
    # Insert both boards before bonding the shared lower clamp. Last move is to the right.
    for key, distance, obstacles in [
        ('display', 2.3, ['front']),
        ('charger', 2.4, ['front', 'display', 'upper_installed', 'mic', 'jst', 'seated_socket']),
        ('carrier_installed', 0, ['front', 'display', 'charger', 'upper_installed', 'jst']),
    ]:
        path = [(-distance, 0, z) for z in np.linspace(20, 0, 41)]
        if distance:
            path.extend((-t, 0, 0) for t in np.linspace(distance, 0, 25)[1:])
        total += check([((key, fixed[key].translate(offset)), (k, fixed[k]))
                        for offset in path for k in obstacles])
    # Check nominal cable shoulders on the assembled case and on the matching port sample.
    for key in ['plug_pc', 'plug_chg']:
        plug = from_scad(folder, key, key + '();')
        total += check([((key, plug), (k, fixed[k])) for k in ('front', 'back', 'charger', 'display')])
        total += check([((key, plug.translate((-29, 0, 0))), ('sample', printed['ports']))])
    # The lid and cell move together. Check the guide pins and the interior obstructions.
    for key in ('back', 'battery'):
        total += check([((key, fixed[key].translate((0, 0, z))), (k, other))
                        for z in np.linspace(0.25, 10, 20)
                        for k, other in fixed.items() if k not in ('back', 'battery')])
    for travel in (0, 1.8, 2.6):
        cap = from_scad(folder, 'cap', f'seated_button({travel});')
        switch = from_scad(folder, 'switch', f'switch_body({travel});')
        assert np.isclose(cap.volume(), printed['button'].volume(), atol=.05)
        total += check([(p, q) for p in (('cap', cap), ('switch', switch)) for q in fixed.items()])
        total += check([(('cap', cap), ('switch', switch))])
    guard = printed['guard'].rotate((90, 0, 90)).translate((-34, 31, -5.2))
    off = from_scad(folder, 'off', 'seated_button(0);')
    total += check([((key, mesh), ('guard', guard.translate((0, shift, 0))))
                    for shift in range(24)
                    for key, mesh in [('back', fixed['back']), ('front', fixed['front']), ('off', off)]])
    # Rest the assembled shell in the optional feet, using the same basis as desk().
    rad = np.deg2rad(25)
    offset = (0, 31*np.sin(rad), 4+23.7*np.sin(rad)+31*np.cos(rad))
    feet = printed['foot'].rotate((90, 0, 90))
    total += check([((key, fixed[key].rotate((-115, 0, 0)).translate(offset)),
                     ('foot', feet.translate((side*14-5, 0, 0))))
                    for side in (-1, 1) for key in ('front', 'back')])
    print(f'{total} nominal intersection checks passed, 3 switch positions. No wire or thermal simulation.')


if __name__ == '__main__':
    with TemporaryDirectory() as tmp:
        main(Path(tmp))
