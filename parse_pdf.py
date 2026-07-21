import re
import json

def clean_text(text):
    return re.sub(r'\s+', ' ', text).strip()

def extract_entries(text):
    # This is a very basic parser for the Soeparno Kamus format
    # It tries to find WORD (DIALECT) DEFINITION : BIAK INDO

    entries = []
    # Pattern to match entry: Word (Dialect) Definition : Example
    # Note: Many entries don't have dialects.
    # We look for a word followed by optional homonym and optional dialect
    # then a definition ending in a colon

    # Let's try a simpler approach: find lines with ':'
    lines = text.split('\n')
    current_entry = None

    for line in lines:
        line = line.strip()
        if not line: continue

        # Check if it looks like a new entry (Starts with Uppercase or specific pattern)
        # In the text dump, entries are often at the start of a column.

        if ':' in line:
            parts = line.split(':', 1)
            header = parts[0].strip()
            content = parts[1].strip()

            # Header might be "AB (N.) kerang"
            # Content might be "si serf- ro yendisare ba mereka tidak mencari kerang di pantai."

            # Simple heuristic for word and definition
            match = re.match(r'^([A-Z\s\-]+)(?:\s+(I|II|III|IV))?(?:\s+\(([^)]+)\))?\s+(.*)$', header)
            if not match:
                # Try without dialect
                match = re.match(r'^([A-Z\s\-]+)(?:\s+(I|II|III|IV))?\s+(.*)$', header)

            if match:
                word = match.group(1).strip()
                homonym = match.group(2) if match.lastindex >= 2 else None
                dialect = match.group(3) if match.lastindex >= 3 and '(' in header else "Umum"
                definition = match.group(match.lastindex).strip()

                # Try to separate examples
                # Example: "si serf- ro yendisare ba mereka tidak mencari kerang di pantai."
                # Heuristic: the first part is Biak, second part is Indonesian.
                # Usually Indonesian translation starts after some Biak words.
                # This is hard to automate perfectly without a dictionary of Biak words.

                entry = {
                    "entri": word,
                    "homonim_ke": homonym,
                    "dialek": dialect,
                    "definisi": definition,
                    "raw_example": content
                }
                entries.append(entry)

    return entries

if __name__ == "__main__":
    with open("extracted_text.txt", "r") as f:
        text = f.read()

    data = extract_entries(text)
    print(json.dumps(data[:10], indent=2))
