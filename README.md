# وادي الضباب — Wadi al-Dabab

لعبة مغامرة قصيرة ثلاثية الأبعاد، مبنية بمحرك Godot 4.7 وتعمل في متصفح الهاتف بالعرض.

A short 3D adventure built with Godot 4.7, playable in a phone browser in landscape.

## المحتوى / What is here

- `scripts/` — GDScript: العالم، البطل، الواجهة، الصوت، منطق المهمة
- `fonts/` — Amiri (SIL Open Font License)
- `audio/` — مؤثرات مولّدة برمجياً
- `docs/` — نسخة الويب المصدّرة (GitHub Pages يخدم هذا المجلد)

## اللعب / Play

افتح رابط GitHub Pages على الهاتف بالعرض. اسحب بإصبعك في النصف الأيسر للحركة، واضغط «ضربة» لصد أرواح الضباب. اجمع ثلاث بذور نور ثم تحدّث إلى حارس الضباب؛ اختياراتك تحدد واحدة من أربع نهايات.

## البناء / Build

```bash
godot --headless --export-release "Web" docs/index.html
```

المحرك: Godot 4.7.2 (MIT). الخط: Amiri (OFL 1.1).
