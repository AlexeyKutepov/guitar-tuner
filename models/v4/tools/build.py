"""Export the enclosure, printable samples, optional accessories and slicer plate."""
from subprocess import run

from plate import ROOT, PLACEMENT, main as make_plate


def build():
    (ROOT / 'stl').mkdir(exist_ok=True)
    for name in [row[0] for row in PLACEMENT] + ['ports', 'coupon', 'guard', 'foot']:
        run(['openscad', '--hardwarnings', '--export-format', 'binstl',
             '-D', f'part="{name}"', '-o', f'stl/{name}.stl', 'tuner.scad'],
            cwd=ROOT, check=True)
    make_plate()


if __name__ == '__main__':
    build()
