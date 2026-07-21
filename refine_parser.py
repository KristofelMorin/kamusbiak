import re
import json

def split_columns(text):
    pages = text.split('Page ')
    all_lines = []

    for page in pages[1:]:
        lines = page.split('\n')
        # Skip header lines (usually first few lines)
        content_lines = lines[3:]

        left_col = []
        right_col = []

        for line in content_lines:
            if not line.strip(): continue
            # Fix split point at 58
            left = line[:58].rstrip()
            right = line[58:].rstrip()
            if left: left_col.append(left)
            if right: right_col.append(right)

        all_lines.extend(left_col)
        all_lines.extend(right_col)

    return all_lines

def parse_entries(lines):
    entries = []
    current_text = ""

    for line in lines:
        # Check if line starts a new entry
        # Pattern: Word starts at index 0-3 and is followed by definition or homonym
        # Or starts with lowercase if it's a sub-entry (indented)

        is_new_entry = False
        # Headword usually starts with a letter and is not heavily indented
        if re.match(r'^[a-z]{1,20}(\s+(I|II|III|IV))?(\s+\([^)]+\))?\s+', line):
            is_new_entry = True
        elif re.match(r'^  [a-z]{1,20}\s+', line): # Sub-entry
            is_new_entry = False # We'll group them for now

        if is_new_entry and current_text:
            entries.append(process_entry(current_text))
            current_text = line
        else:
            current_text += " " + line

    if current_text:
        entries.append(process_entry(current_text))

    return [e for e in entries if e]

def process_entry(text):
    text = re.sub(r'\s+', ' ', text).strip()
    if not text: return None

    # Try to find the colon which separates head+def from examples
    if ':' not in text: return None

    head_def, example = text.split(':', 1)

    # Parse headword, homonym, dialect, definition
    # Pattern: word [homonym] [(dialect)] definition
    match = re.match(r'^([a-z\-]+)(?:\s+(I|II|III|IV))?(?:\s+\(([^)]+)\))?\s+(.*)$', head_def, re.IGNORECASE)

    if not match: return None

    word = match.group(1).upper()
    homonym = match.group(2)
    dialect = match.group(3) or "Umum"
    definition = match.group(4).strip()

    # Try to split Biak and Indonesian in example
    # Heuristic: Find common Indonesian words or use punctuation
    # This is still a bit of a guess
    example = example.strip()

    return {
        "entri": word,
        "homonim_ke": 1 if homonym == 'I' else (2 if homonym == 'II' else (3 if homonym == 'III' else None)),
        "dialek": dialect,
        "kelas_kata": "Kata",
        "definisi": [{
            "arti": definition,
            "contoh_penggunaan": {
                "kalimat_biak": example,
                "terjemahan_indonesia": ""
            }
        }]
    }

if __name__ == "__main__":
    with open("extracted_text.txt", "r") as f:
        text = f.read()

    lines = split_columns(text)
    # Print first 20 lines to debug
    for i, line in enumerate(lines[:20]):
        print(f"{i}: '{line}'")

    data = parse_entries(lines)
    print(json.dumps(data[:30], indent=2))
