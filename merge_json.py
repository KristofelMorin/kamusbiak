import json
import re

def merge():
    try:
        with open('data-kamus.json', 'r') as f:
            base_data = json.load(f)
    except FileNotFoundError:
        base_data = []

    try:
        with open('extracted_kamus.json', 'r') as f:
            new_data = json.load(f)
    except FileNotFoundError:
        print("extracted_kamus.json not found.")
        return

    # Find last ID
    last_id = 0
    existing_entries = set()

    for item in base_data:
        # Extract number from BIAK_001
        match = re.search(r'BIAK_(\d+)', item.get('id', ''))
        if match:
            last_id = max(last_id, int(match.group(1)))

        # Track existing entries to avoid duplicates
        key = (item['entri'].upper(), item.get('homonim_ke'))
        existing_entries.add(key)

    added_count = 0
    for item in new_data:
        key = (item['entri'].upper(), item.get('homonim_ke'))

        # Heuristic: skip if word exists or if word is too short (noise)
        if key in existing_entries:
            continue

        if len(item['entri']) < 2 and item['entri'] not in ['A']:
            continue

        last_id += 1
        item['id'] = f"BIAK_{last_id:03d}"

        # Ensure consistent structure
        if 'sub_entri' not in item:
            item['sub_entri'] = []

        base_data.append(item)
        added_count += 1

    with open('data-kamus.json', 'w') as f:
        json.dump(base_data, f, indent=2)

    print(f"Berhasil menambahkan {added_count} entri baru ke data-kamus.json.")

if __name__ == "__main__":
    merge()
