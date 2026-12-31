"""Write a neutral millimetre 3MF plate from the binary STL files exported by OpenSCAD."""
from pathlib import Path
from struct import unpack_from, iter_unpack, pack
from zipfile import ZipFile, ZIP_DEFLATED
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
# Distinct objects let the slicer assign independent materials and settings.
PLACEMENT = [
    ('front', 50, 37), ('back', 50, 107), ('rail', 0, 151),
    ('rail', 0, 165), ('strap', 51, 166), ('button', 100, 151),
    ('socket', 51, 151), ('bridge', 93, 169),
]


def mesh_for(obj, filename):
    data = filename.read_bytes()
    assert len(data) == 84 + unpack_from('<I', data, 80)[0]*50
    mesh = ET.SubElement(obj, 'mesh')
    vertices = ET.SubElement(mesh, 'vertices')
    triangles = ET.SubElement(mesh, 'triangles')
    ids = {}
    for face in iter_unpack('<12fH', data[84:]):
        tri = []
        for i in [3, 6, 9]:
            pt = face[i:i+3]
            if pt not in ids:
                ids[pt] = str(len(ids))
                ET.SubElement(vertices, 'vertex', dict(zip('xyz', (f'{v:.8f}' for v in pt))))
            tri.append(ids[pt])
        ET.SubElement(triangles, 'triangle', dict(zip(('v1','v2','v3'), tri)))


def main():
    # The binary STL plate preserves all triangles without a second CGAL union.
    plate = bytearray()
    for name, x, y in PLACEMENT:
        raw = (ROOT / 'stl' / (name+'.stl')).read_bytes()
        for row in iter_unpack('<12fH', raw[84:]):
            tri = list(row)
            for i in [3, 6, 9]:
                tri[i] += x
                tri[i+1] += y
            plate.extend(pack('<12fH', *tri))
    (ROOT / 'stl' / 'plate.stl').write_bytes(pack('<80sI', b'Guitar Tuner Rev05', len(plate)//50) + plate)
    m = ET.Element('model', unit='millimeter',
                   xmlns='http://schemas.microsoft.com/3dmanufacturing/core/2015/02')
    resources = ET.SubElement(m, 'resources')
    build = ET.SubElement(m, 'build')
    for num, (name, x, y) in enumerate(PLACEMENT, start=1):
        obj = ET.SubElement(resources, 'object', id=str(num), name=f'{num}_{name}', type='model')
        mesh_for(obj, ROOT / 'stl' / (name+'.stl'))
        ET.SubElement(build, 'item', objectid=str(num), transform=f'1 0 0 0 1 0 0 0 1 {x} {y} 0')
    with ZipFile(ROOT / 'tuner.3mf', 'w', compression=ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml', """<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
          <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
          <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
        </Types>""")
        z.writestr('_rels/.rels', """<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
        </Relationships>""")
        z.writestr('3D/3dmodel.model', ET.tostring(m, encoding='utf-8', xml_declaration=True))


if __name__ == '__main__':
    main()
