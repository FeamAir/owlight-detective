#!/usr/bin/env python3
"""Сверка «что звучит — что на экране» для v02/p3. 
  python3 team/video/voice_sync_check.py v02|p3|v03|v03b
Запасная проверка, пока у ключа ElevenLabs нет права speech_to_text (тогда — stt_check.py).
Звук берётся из готового mp4 (дорожка ролика), окно каждой реплики — по плану сборки.
1) выравнивание (pocketsphinx align) текста субтитра без кавычек на звук окна: слова и время;
2) грамматика «[тег] текст» — не произнесён ли тег тона;
3) свободное распознавание окна (слабая модель, для справки)."""
import importlib, re, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pocketsphinx import Decoder  # pip install pocketsphinx (модель en-us внутри пакета)
which = sys.argv[1]
m = importlib.import_module({"v02": "v02_build", "p3": "p3_build", "v03": "v03_build", "v03b": "v03b_build", "v03c1": "v03c1_build", "v03c2": "v03c2_build"}[which])
vos = m.vo_tracks()
seg, total = m.plan(vos)
SR = m.SR
mp4 = m.OUT / f"{m.SPEC['id']}.mp4"
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(mp4), "-vn", "-ac", "1", "-ar", "16000", "-f", "s16le", "-"],
                     capture_output=True, check=True).stdout
def norm(s):
    s = s.replace("’", "'").replace("“", "").replace("”", "")
    s = re.sub(r"\b30\b", "thirty", s); s = re.sub(r"\b4\b", "four", s); s = re.sub(r"\b5\b", "five", s)
    return re.findall(r"[a-z']+", s.lower())
def window(a, b):
    return raw[int(a * 16000) * 2:int(b * 16000) * 2]
def words(d, off):
    return [(s.word.split("(")[0], off + s.start_frame / 100) for s in d.seg() if s.word not in ("<s>", "</s>", "<sil>", "[NOISE]", "(NULL)")]
print(f"ролик {mp4.name}: {total:.2f} с")
print("| время | звучит (выравнивание/распознавание) | на экране | совпадает? |")
for x in seg:
    if x[2] is None: continue
    i = x[2]
    a0 = x[4] + x[3]; a1 = a0 + len(vos[i]) / SR
    sub = m.SUBS[i] if isinstance(m.SUBS[i], str) else m.SUBS[i][1]
    vo = m.SPEC["vo"][i]
    spoken_src = vo["text"]
    w0, w1 = max(0, a0 - 0.15), a1 + 0.15
    pcm = window(w0, w1)
    # 1) выравнивание
    d = Decoder(samprate=16000, loglevel="FATAL", bestpath=False)
    toks = norm(sub)
    d.set_align_text(" ".join(toks))
    d.start_utt(); d.process_raw(pcm, full_utt=True); d.end_utt()
    al = words(d, w0)
    ok_align = [w for w, _ in al] == toks
    # 2) тег тона: грамматика с необязательными словами-тегами в начале
    tagw = ["dryly", "softly", "warmly", "sighs"]
    g = f"#JSGF V1.0;\ngrammar g;\npublic <s> = [<tag>] {' '.join(toks)};\n<tag> = {' | '.join(tagw)};\n"
    d2 = Decoder(samprate=16000, loglevel="FATAL")
    d2.add_jsgf_string("g", g); d2.activate_search("g")
    d2.start_utt(); d2.process_raw(pcm, full_utt=True); d2.end_utt()
    hyp2 = d2.hyp().hypstr if d2.hyp() else ""
    tag_spoken = bool(vo.get("tag")) and any(t in hyp2.split()[:1] for t in tagw)   # тег мог прозвучать только там, где он есть
    # 3) свободное распознавание
    d3 = Decoder(samprate=16000, loglevel="FATAL")
    d3.start_utt(); d3.process_raw(pcm, full_utt=True); d3.end_utt()
    free = d3.hyp().hypstr if d3.hyp() else ""
    same_text = norm(spoken_src) == toks
    verdict = "да" if (same_text and ok_align and not tag_spoken) else "НЕТ"
    s0 = a0 - 0.05; s1 = min(a1 + 0.25, x[4] + x[1] + (1.2 if x[0] == "lineup2" else 0))
    print(f"| голос {a0:.2f}–{a1:.2f} / субтитр {s0:.2f}–{s1:.2f} | {spoken_src}{' (тег не звучит)' if vo.get('tag') and not tag_spoken else ''} | {sub} | {verdict} |")
    print(f"|  | выравнивание: {' '.join(f'{w}@{t:.2f}' for w, t in al)} |  |  |")
    print(f"|  | своб. распознавание (слабая модель): {free} |  |  |")
    print(f"|  | грамматика с тегами: {hyp2} ; align_ok={ok_align} |  |  |")
