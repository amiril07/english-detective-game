# Saran Sistem Python untuk Tag Quest

Game ini adalah game belajar bahasa Inggris (tag questions) yang berjalan
offline di Flutter/Flame. Pipeline Python lama (training model ONNX untuk
memprediksi bluff) sudah dihapus karena:

- perilakunya sebenarnya deterministik dan sudah bisa dihitung di Dart;
- menambah dependency runtime (`flutter_onnxruntime`) dan ukuran build;
- tidak memberi nilai belajar langsung ke pemain.

Python tetap berguna, tetapi sebaiknya **bukan sebagai AI real-time di dalam
game**. Berikut peran yang paling cocok, diurutkan dari yang paling relevan.

## 1. Content pipeline + validator soal (paling cocok)

Pipeline offline untuk mengelola bank soal tag questions.

- Input: file YAML/JSON per kasus (briefing, evidence, turns, options,
  reactions, coach, hint).
- Validasi:
  - setiap turn punya tepat 4 opsi: 1 optimal, 1 partial, 1 off-topic, 1 wrong;
  - setiap grade punya reaction + coach;
  - polaritas tag benar (positif → negatif, negatif → positif);
  - pronoun dan helper verb cocok dengan subjek/tense;
  - tidak ada opsi duplikat atau ambigu;
  - estimasi level CEFR dan readability.
- Output: file Dart/JSON siap dipakai game + laporan coverage grammar.

Contoh stack: Python 3.12, Pydantic, PyYAML, spaCy (`en_core_web_sm`),
Rich, pytest. Jalankan lewat CLI atau pre-commit/GitHub Actions.

Manfaat: konten adalah inti game belajar bahasa, jadi kualitas dan konsistensi
soal jauh lebih penting daripada model AI.

## 2. Analitik kesulitan & tuning gameplay (offline)

Game mengekspor data anonim (grade yang dipilih, waktu jawab, AP terpakai,
turn berhenti) ke JSON. Python mengolahnya untuk menjawab:

- aturan tag mana yang paling sering salah;
- distractor mana yang paling menipu;
- di turn mana pemain paling sering kalah;
- apakah 3 AP per level terlalu ketat;
- berapa pressure/HP ideal per level.

Contoh stack: pandas, numpy, matplotlib, Jupyter, DuckDB. Hasilnya berupa
laporan dan rekomendasi angka, bukan server yang harus online.

## 3. Opsional: pronunciation coach (FastAPI + ASR)

Ini penggunaan Python/AI yang paling bernilai untuk game belajar bahasa:
mode berbicara, pemain mengucapkan tag question, lalu dinilai.

- `faster-whisper` untuk speech-to-text;
- penilaian kata/fonem (wav2vec2, Montreal Forced Aligner, atau layanan
  pronunciation assessment);
- FastAPI mengembalikan skor + tips artikulasi;
- game tetap punya fallback offline (mode pilihan ganda) bila server mati.

Butuh server/GPU dan koneksi; jadikan mode opsional, bukan syarat main.

## 4. Opsional: dialogue generator dengan LLM (online, dibatasi)

LLM bisa membuat reaksi suspek yang lebih hidup, tetapi jangan dipakai untuk
menilai jawaban inti. Gunakan sebagai mode "interogasi bebas" dengan:

- rubrik grammar yang ketat;
- cache jawaban;
- moderasi;
- fallback ke dialog yang sudah ditulis manusia.

Stack: FastAPI + Ollama (lokal) atau API hosted. Hindari untuk loop utama
karena latensi, biaya, dan kebutuhan offline.

## Yang sebaiknya dihindari

- Model ML real-time per turn untuk aturan yang deterministik.
- Backend live untuk game single-player offline.
- Menaruh Python di jalur kritis gameplay (start game, jawab soal, result).
- Training model hanya untuk meniru aturan yang sudah diketahui.

## Roadmap singkat

1. **Sekarang**: `tools/content/` untuk validasi bank soal + export Dart.
2. **Setelah ada pemain**: pipeline analitik dari export JSON untuk tuning
   AP/HP/pressure dan urutan kasus.
3. **Fitur lanjutan**: pronunciation coach FastAPI sebagai mode opsional.
