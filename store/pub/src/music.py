# Musique originale pour la vidéo Hand (créée par calcul, sans droits d'auteur).
# 120 BPM, rythme maqsoum (darbouka), basse, mélodie pincée, whoosh aux transitions.
import numpy as np, wave, sys
SR = 44100
DUR = float(sys.argv[1]) if len(sys.argv) > 1 else 16.5
N = int(SR * DUR)
mix = np.zeros(N)
BEAT = 0.5          # 120 BPM
E = BEAT / 2        # croche
rng = np.random.default_rng(7)

def add(sig, t, gain=1.0):
    i = int(t * SR)
    if i >= N: return
    sig = sig[: N - i]
    mix[i:i + len(sig)] += gain * sig

def env(n, a=0.005, d=0.3):
    t = np.arange(n) / SR
    return np.minimum(t / a, 1) * np.exp(-t / d)

def doum():
    n = int(0.35 * SR); t = np.arange(n) / SR
    f = 70 + 90 * np.exp(-t / 0.03)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(n, 0.002, 0.12)

def tek(g=1.0):
    n = int(0.08 * SR)
    s = rng.standard_normal(n)
    s = np.diff(s, prepend=0)              # bruit aigu
    return g * s * env(n, 0.001, 0.015) * 0.5

def pluck(freq, dur=0.4, bright=3):
    n = int(dur * SR); t = np.arange(n) / SR
    s = sum(np.sin(2 * np.pi * freq * k * t) / k ** 1.4 for k in range(1, bright + 1))
    return s * env(n, 0.003, dur / 3)

def bass(freq, dur):
    n = int(dur * SR); t = np.arange(n) / SR
    s = np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(2 * np.pi * 2 * freq * t)
    return s * env(n, 0.01, dur * 0.8)

def whoosh(dur=0.6):
    n = int(dur * SR)
    s = rng.standard_normal(n)
    k = np.linspace(0.02, 0.6, n)                    # filtre qui s'ouvre
    y = np.zeros(n); acc = 0.0
    for i in range(n):
        acc += k[i] * (s[i] - acc); y[i] = acc
    shape = np.sin(np.pi * np.linspace(0, 1, n)) ** 2
    return y * shape * 0.6

def note(name):
    names = {'D': 0, 'E': 2, 'F': 3, 'G': 5, 'A': 7, 'Bb': 8, 'C': 10}
    n, o = name[:-1], int(name[-1])
    return 293.66 * 2 ** ((names[n] + 12 * (o - 4)) / 12)

END = 13.0       # début de la carte de fin
INTRO = 2.5      # premier écran : seulement darbouka légère

# Darbouka maqsoum : D T _ T D _ T _
pattern = ['D', 'T', None, 'T', 'D', None, 'T', None]
t = 0.0; k = 0
while t < END:
    p = pattern[k % 8]
    if p == 'D': add(doum(), t, 0.9)
    if p == 'T': add(tek(), t, 0.6)
    if t >= INTRO and k % 2 == 1: add(tek(0.4), t + E / 2, 0.3)   # petites ghost notes
    t += E; k += 1

# Basse (une mesure = 4 temps = 2 s) : Dm - Bb - C - Dm
prog = ['D2', 'Bb1', 'C2', 'D2']
bar = 0; t = INTRO
while t < END:
    r = note(prog[bar % 4])
    for b, mult in enumerate([1, 1, 2, 1]):
        add(bass(r * mult, BEAT * 0.9), t + b * BEAT, 0.5)
    t += 4 * BEAT; bar += 1

# Mélodie pincée (motif répété, sur la gamme de ré mineur)
motif = ['A4', 'D5', 'C5', 'A4', 'G4', 'F4', 'G4', 'A4']
t = INTRO; k = 0
while t < END - 0.01:
    if k % 8 not in (3, 7):
        add(pluck(note(motif[k % 8]), 0.45), t, 0.28)
    t += E * 2 if k % 2 else E; k += 1

# Whoosh à chaque changement d'écran
for tt in [2.5, 6.0, 9.5, 13.0]:
    add(whoosh(), tt - 0.3, 0.9)

# Fin : accord ré mineur + petit « ding »
for nm in ['D3', 'F3', 'A3', 'D4']:
    add(pluck(note(nm), 3.0, 4), END, 0.35)
add(doum(), END, 1.0)
add(pluck(note('D6'), 1.5, 1), END + 0.5, 0.25)

# Fondu de sortie, normalisation, stéréo
fade = int(1.0 * SR)
mix[-fade:] *= np.linspace(1, 0, fade)
mix = np.tanh(1.2 * mix / np.max(np.abs(mix)))
mix = mix / np.max(np.abs(mix)) * 0.85
st = np.stack([mix, np.roll(mix, int(0.008 * SR)) * 0.95], axis=1)
data = (st * 32767).astype('<i2').tobytes()
with wave.open(sys.argv[2] if len(sys.argv) > 2 else 'music.wav', 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data)
print('ok')
