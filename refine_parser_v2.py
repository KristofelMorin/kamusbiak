import re
import json

def process_file(filepath):
    with open(filepath, 'r') as f:
        lines = f.readlines()

    # Heuristic: find the average split point
    # Usually around 55-60
    split_point = 58

    linear_text = []

    # We need to process page by page to avoid mixing columns across pages
    # Since we don't have page markers, we'll try to detect big gaps in lines
    # Or just process everything linearly which might work if we're careful.

    left_side = []
    right_side = []

    for line in lines:
        if len(line) < 10: continue
        left = line[:split_point].rstrip()
        right = line[split_point:].rstrip()

        # Simple heuristic: if a line has a lot of spaces and then text, it's likely starting a new page or section
        if '        ' in line and len(line.strip()) < 20:
            # Join what we have and reset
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

def extract_entries(full_text):
    # Pattern: WORD [I|II] [(DIALECT)] DEFINITION : BIAK_EXAMPLE INDO_EXAMPLE
    # Entries often start with a word in ALL CAPS or just a short word followed by a colon soon after.

    # Split by entries. Heuristic: lowercase word at start of logical line followed by definition and colon.
    # Looking at the text, many entries are lowercase!
    # "a kayu:", "ab (N.) kerang", "aba I meliputi:"

    # Let's try splitting by the pattern: "word [I|II] (dialect) definition :"
    # This regex looks for: 1-3 lowercase words, optional homonym, optional dialect, some text, then a colon.
    entry_pattern = r'(\b[a-z\-]{1,20}\b(?:\s+[I|II|III]{1,3})?(?:\s+\([^)]+\))?\s+[^:]+:)'

    parts = re.split(entry_pattern, full_text)

    entries = []
    for i in range(1, len(parts), 2):
        header = parts[i]
        examples = parts[i+1] if i+1 < len(parts) else ""

        # Clean header
        header = re.sub(r'\s+', ' ', header).strip()

        # Extract word, homonym, dialect, definition
        # word (I) (dialect) definition :
        match = re.match(r'^([a-z\-]+)(?:\s+(I|II|III))?(?:\s+\(([^)]+)\))?\s+(.*):$', header, re.IGNORECASE)

        if match:
            word = match.group(1).upper()
            homonym = match.group(2)
            dialect = match.group(3) or "Umum"
            definition = match.group(4).strip()

            # Clean examples
            examples = re.sub(r'\s+', ' ', examples).strip()

            entries.append({
                "entri": word,
                "homonim_ke": 1 if homonym == 'I' else (2 if homonym == 'II' else (3 if homonym == 'III' else None)),
                "dialek": dialect,
                "kelas_kata": "Kata",
                "definisi": [{
                    "arti": definition,
                    "contoh_penggunaan": {
                        "kalimat_biak": examples[:200], # truncated for now
                        "terjemahan_indonesia": ""
                    }
                }]
            })

    return entries

if __name__ == "__main__":
    text = process_file("extracted_text.txt")
    entries = extract_entries(text)
    print(f"Extracted {len(entries)} entries.")
    print(json.dumps(entries[:10], indent=2))
