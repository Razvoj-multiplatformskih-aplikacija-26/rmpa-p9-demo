"""Vreme do prvog frejma za četiri režima aplikacije termini_host.

Po jedno probno pokretanje svakog režima se odbacuje, zatim ide 15 rundi; redosled režima u rundi
je nasumičan (seme 8). Pre svakog pokretanja aplikacija se zaustavi. Ispisuju se sva merenja."""
import random, re, statistics as st, subprocess, sys, time

P = 'rs.raf.p08.host'
MODES = {'nativni': 6, 'nov': 8, 'kesiran': 7, 'grupa': 7}


def adb(*args):
    return subprocess.run(['adb', *args], capture_output=True, text=True).stdout


def run(mode):
    adb('shell', 'am', 'force-stop', P)
    time.sleep(1.5)
    adb('logcat', '-c')
    adb('shell', 'am', 'start', '-n', f'{P}/.MainActivity', '--es', 'mode', mode)
    time.sleep(MODES[mode])
    hits = re.findall(r'prvi (?:Flutter )?frejm posle ([\d.]+) ms', adb('logcat', '-d', '-s', 'P8DEMO3:I'))
    return float(hits[-1]) if hits else None


random.seed(8)
for mode in MODES:
    print('proba (odbačeno)', mode, run(mode), flush=True)
results = {m: [] for m in MODES}
for k in range(15):
    order = list(MODES)
    random.shuffle(order)
    for mode in order:
        results[mode].append(run(mode))
for mode, values in results.items():
    ok = [v for v in values if v is not None]
    print(f'{mode}: n={len(ok)} od {len(values)}, medijana {st.median(ok):.1f}, raspon {min(ok):.1f}–{max(ok):.1f}')
    print('   ', values)
