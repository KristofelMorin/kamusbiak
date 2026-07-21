import re
import json

def process_file(filepath):
    with open(filepath, 'r') as f:
        lines = f.readlines()

    left_col = []
    right_col = []

    for line in lines:
        if len(line.strip()) < 5: continue

        # Heuristic: split by a large gap of spaces (at least 8)
        parts = re.split(r'\s{8,}', line.rstrip())

        if len(parts) >= 2:
            left_col.append(parts[0])
            right_col.append(parts[1])
        elif len(line) > 40:
            # Might be just one column or long line
            # If it starts with many spaces, it's likely right column or indented left
            if line.startswith(' ' * 20):
                right_col.append(line.strip())
            else:
                left_col.append(line.strip())
        else:
            left_col.append(line.strip())

    return left_col + right_col

def parse_lines(lines):
    entries = []
    current_entry = None

    # regex for entry: WORD [I|II] (Dialect) Definition
    # Entry usually starts with uppercase or is a short word at start of block

    for line in lines:
        line = line.strip()
        if not line: continue

        # Look for pattern: word [I|II] [dialect] definition : examples
        if ':' in line:
            parts = line.split(':', 1)
            header = parts[0].strip()
            example = parts[1].strip()

            # Match WORD [I|II] (DIALECT) DEFINITION
            # Heuristic: definition is the last part before ':'
            header_parts = re.split(r'\s+', header)
            if not header_parts: continue

            word = header_parts[0]
            # Clean non-alphanumeric from word start
            word = re.sub(r'^[^a-zA-Z]+', '', word)
            if not word: continue

            # Check for homonym
            homonym = None
            start_idx = 1
            if len(header_parts) > 1 and header_parts[1] in ['I', 'II', 'III', 'IV']:
                homonym = header_parts[1]
                start_idx = 2

            # Check for dialect
            dialect = "Umum"
            if len(header_parts) > start_idx and header_parts[start_idx].startswith('('):
                dialect = header_parts[start_idx].strip('()')
                start_idx += 1

            definition = " ".join(header_parts[start_idx:])

            entries.append({
                "entri": word.upper(),
                "homonim_ke": 1 if homonym == 'I' else (2 if homonym == 'II' else (3 if homonym == 'III' else None)),
                "dialek": dialect,
                "kelas_kata": "Kata", # hard to guess
                "definisi": [{
                    "arti": definition,
                    "contoh_penggunaan": {
                        "kalimat_biak": example,
                        "terjemahan_indonesia": "" # hard to separate
                    }
                }]
            })

    return entries

if __name__ == "__main__":
    lines = process_file("extracted_text.txt")
    entries = parse_lines(lines)
    print(json.dumps(entries[:20], indent=2))
