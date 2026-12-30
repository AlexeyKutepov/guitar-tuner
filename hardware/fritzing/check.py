"""Check both views of the tuner harness, including bends, without Fritzing."""
from collections import defaultdict
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

# Individual external wires. Internal module connections are checked separately.
EXPECTED = {
    'U1.3V3 U2.VDD', 'U1.GND U2.GND', 'U2.GND U2.L/R',
    'U1.18 U2.SCK', 'U1.19 U2.WS', 'U1.20 U2.SD',
    'U1.VBUS U3.VBUS', 'U1.USB_GND U3.USB_GND',
    'SW1.1 U3.EN', 'SW1.2 U3.GND', 'B1.BAT+ U3.JST_P', 'B1.BAT- U3.JST_N',
}
BUSES = {
    'U1': [{'GND', 'USB_GND'}, {'VBUS', '5V'}],
    'U3': [{'GND', 'GND1', 'GND2', 'USB_GND', 'JST_N'},
           {'VBUS', '5V'}, {'JST_P', 'BAT'}],
}


def check(archive, instances, view):
    pads, edges, wires = {}, defaultdict(set), set()
    for part in instances:
        idx = part.get('modelIndex')
        node = part.find('views/' + view)
        if node is None:
            continue
        mid = part.get('moduleIdRef')
        if mid == 'WireModuleID':
            wires.add(idx)
        else:
            ref = part.findtext('title')
            module = ET.fromstring(archive.read('part.' + mid + '.fzp'))
            path = module.find('views/' + view + '/layers').get('image')
            svg = ET.fromstring(archive.read('svg.' + path.replace('/', '.')))
            for pin in module.findall('connectors/connector'):
                pad = pin.find('views/' + view + '/p').get('svgId')
                assert len(svg.findall(f".//*[@id='{pad}']")) == 1, (ref, pad)
                pads[idx, pin.get('id')] = ref + '.' + pin.get('name')
            buses = [{pads[idx, c.get('connectorId')].split('.')[1] for c in bus}
                     for bus in module.findall('buses/bus')]
            assert buses == BUSES.get(ref, []), (ref, buses)
        for pin in node.findall('connectors/connector'):
            for end in pin.findall('connects/connect'):
                edges[idx, pin.get('connectorId')].add(
                    (end.get('modelIndex'), end.get('connectorId')))
    for src, ends in edges.items():
        for dst in ends:
            assert src in edges[dst], (src, dst)
    pairs, used = [], set()
    for src, name in pads.items():
        for idx, pin in edges[src]:
            seen = set()
            while idx in wires:
                assert idx not in seen, 'Wire loop'
                seen.add(idx)
                used.add(idx)
                other = 'connector1' if pin == 'connector0' else 'connector0'
                [(idx, pin)] = edges[idx, other]
            pairs.append(' '.join(sorted([name, pads[idx, pin]])))
    assert used == wires and len(pads) == 43
    assert set(pairs) == EXPECTED, set(pairs) ^ EXPECTED
    assert all(pairs.count(pair) == 2 for pair in EXPECTED)
    print(f'{view}: {len(pads)} contacts, {len(wires)} segments, 12 links OK')


if __name__ == '__main__':
    with ZipFile(Path(__file__).with_name('tuner.fzz')) as archive:
        assert archive.testzip() is None
        sketch = ET.fromstring(archive.read('tuner.fz'))
        for view in ['breadboardView', 'schematicView']:
            check(archive, sketch.findall('instances/instance'), view)
