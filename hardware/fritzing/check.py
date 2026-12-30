"""Check both views of the tuner harness, including bends, without Fritzing."""
from collections import defaultdict
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

# Individual external wires. Internal module connections are checked separately.
EXPECTED = {
    'U1.3V3 U2.VDD', 'U1.GND U2.GND', 'U2.GND U2.L/R',
    'U1.18 U2.SCK', 'U1.19 U2.WS', 'U1.20 U2.SD',
    'U1.VBUS U4.VOUT+', 'U1.USB_GND U4.VOUT-',
    'SW1.A1 U4.VIN+', 'SW1.A2 U3.OUT+', 'U3.OUT- U4.VIN-',
    'J2.L+ U3.B+', 'J2.L- U3.B-', 'B1.BAT+ J2.P+', 'B1.BAT- J2.P-',
}
BUSES = {
    'U1': [{'GND', 'USB_GND'}, {'VBUS', '5V'}],
    'U3': [{'IN-', 'OUT-'}, {'B+', 'OUT+'}],
    'U4': [{'VIN-', 'VOUT-'}],
    'J2': [{'L+', 'P+'}, {'L-', 'P-'}],
}


def check_power(pairs, on):
    """Check static wiring only. Do not model converters or protection MOSFETs."""
    nets = defaultdict(set)
    for pair in pairs:
        a, b = pair.split()
        nets[a].add(b)
        nets[b].add(a)
    for ref, groups in BUSES.items():
        for group in groups:
            contacts = {ref + '.' + name for name in group}
            for pin in contacts:
                nets[pin].update(contacts)
    contact = 'SW1.A1' if on else 'SW1.A3'
    nets['SW1.A2'].add(contact)
    nets[contact].add('SW1.A2')

    def net(start):
        seen, todo = set(), {start}
        while todo:
            pin = todo.pop()
            seen.add(pin)
            todo.update(nets[pin] - seen)
        return seen

    battery = net('B1.BAT+')
    assert ('U4.VIN+' in battery) == on
    assert net('B1.BAT-') == {'B1.BAT-', 'J2.P-', 'J2.L-', 'U3.B-'}
    assert {'U4.VIN-', 'U3.OUT-', 'U1.USB_GND', 'U2.L/R'} <= net('U2.GND')
    assert not (net('U2.GND') & battery)
    assert net('U1.VBUS') == {'U1.VBUS', 'U1.5V', 'U4.VOUT+'}
    assert net('U1.3V3') == {'U1.3V3', 'U2.VDD'}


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
    assert used == wires and len(pads) == 48
    assert set(pairs) == EXPECTED, set(pairs) ^ EXPECTED
    assert all(pairs.count(pair) == 2 for pair in EXPECTED)
    for on in (False, True):
        check_power(pairs, on)
    print(f'{view}: {len(pads)} contacts, {len(wires)} segments, {len(EXPECTED)} links, switch ON/OFF OK')


if __name__ == '__main__':
    with ZipFile(Path(__file__).with_name('tuner.fzz')) as archive:
        assert archive.testzip() is None
        sketch = ET.fromstring(archive.read('tuner.fz'))
        for view in ['breadboardView', 'schematicView']:
            check(archive, sketch.findall('instances/instance'), view)
