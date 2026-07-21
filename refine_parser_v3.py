import re
import json

def process_file(filepath):
    with open(filepath, 'r') as f:
        lines = f.readlines()

    split_point = 58
    linear_text = []
    left_side = []
    right_side = []

    for line in lines:
        if len(line) < 10: continue
        left = line[:split_point].rstrip()
        right = line[split_point:].rstrip()

        if '        ' in line and len(line.strip()) < 20:
            linear_text.extend(left_side)
            linear_text.extend(right_side)
            left_side = []
            right_side = []
            continue

        if left: left_side.append(left)
        if right: right_side.append(right)

    linear_text.extend(left_side)
    linear_text.extend(right_side)

    return " ".join(linear_text)

def process_example(raw_example):
    # This is a heuristic to separate Biak from Indonesian
    # Usually: Biak words... Indonesian translation
    # Indonesian often starts with ia, mereka, engkau, kita, saya, dia, -nya, adalah, itu.

    words = raw_example.split(' ')
    indo_markers = ['ia', 'mereka', 'engkau', 'kita', 'saya', 'dia', 'adalah', 'itu', 'untuk', 'membuat', 'jangan', 'tidak', 'di']

    split_idx = -1
    for i, word in enumerate(words):
        if word.lower() in indo_markers and i > 1:
            split_idx = i
            break

    if split_idx != -1:
        biak = " ".join(words[:split_idx])
        indo = " ".join(words[split_idx:])
        return biak, indo
    else:
        return raw_example, ""

def extract_entries(full_text):
    entry_pattern = r'(\b[a-z\-]{1,20}\b(?:\s+[I|II|III]{1,3})?(?:\s+\([^)]+\))?\s+[^:]+:)'
    parts = re.split(entry_pattern, full_text)

    entries = []
    for i in range(1, len(parts), 2):
        header = parts[i]
        examples_block = parts[i+1] if i+1 < len(parts) else ""

        header = re.sub(r'\s+', ' ', header).strip()
        match = re.match(r'^([a-z\-]+)(?:\s+(I|II|III))?(?:\s+\(([^)]+)\))?\s+(.*):$', header, re.IGNORECASE)

        if match:
            word = match.group(1).upper()
            if len(word) <= 1 and word not in ['A']: continue # Skip noise

            homonym = match.group(2)
            dialect = match.group(3) or "Umum"
            definition = match.group(4).strip()

            examples_block = re.sub(r'\s+', ' ', examples_block).strip()

            # Sub-entries might be hidden in the examples_block
            # For now, let's just take the first example
            biak, indo = process_example(examples_block)

            entries.append({
                "entri": word,
                "homonim_ke": 1 if homonym == 'I' else (2 if homonym == 'II' else (3 if homonym == 'III' else None)),
                "dialek": dialect,
                "kelas_kata": "Kata",
                "definisi": [{
                    "arti": definition,
                    "contoh_penggunaan": {
                        "kalimat_biak": biak,
                        "terjemahan_indonesia": indo
                    }
                }]
            })

    return entries

if __name__ == "__main__":
    text = process_file("extracted_text.txt")
    entries = extract_entries(text)

    # Filter out common noise
    noise = ['SI', 'I', 'W', 'RO', 'BA', 'MA', 'NA', 'BE']
    entries = [e for e in entries if e['entri'] not in noise]

    with open("extracted_kamus.json", "w") as f:
        json.dump(entries, f, indent=2)

    print(f"Extracted {len(entries)} entries and saved to extracted_kamus.json")
    print(json.dumps(entries[:5], indent=2))
