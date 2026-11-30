
import csv
import re
import unicodedata
from pathlib import Path
from functools import lru_cache

DATA_FILE = Path(__file__).parent / "data" / "kode_wilayah.csv"


def normalize(text):
    text = unicodedata.normalize("NFKD", str(text or ""))
    text = "".join(
        c for c in text if not unicodedata.combining(c)
    )
    text = text.lower()

    text = re.sub(
        r"\b(kabupaten|kab\.?|kota administrasi|kota|provinsi|prov\.?)\b",
        " ",
        text
    )

    text = re.sub(r"[^a-z0-9]+", " ", text)
    return " ".join(text.split())


@lru_cache(maxsize=1)
def load_regions():
    if not DATA_FILE.exists():
        raise FileNotFoundError(
            f"File referensi wilayah tidak ditemukan: {DATA_FILE}"
        )

    regions = {}

    with open(DATA_FILE, "r", encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)

        required = {"Level", "Code", "Name", "Parent"}
        if not required.issubset(set(reader.fieldnames or [])):
            raise ValueError("Kolom CSV tidak sesuai.")

        for row in reader:
            code = (row.get("Code") or "").strip()
            if not code:
                continue

            parent = (row.get("Parent") or "").strip()
            parent_code = (
                parent.split(" - ", 1)[0].strip()
                if parent else None
            )

            regions[code] = {
                "level": int(row["Level"]),
                "code": code,
                "name": row["Name"].strip(),
                "normalized": normalize(row["Name"]),
                "parent": parent_code
            }

    return regions


def contains_name(address, name):
    pattern = (
        r"(?<![a-z0-9])"
        + re.escape(name)
        + r"(?![a-z0-9])"
    )
    return bool(re.search(pattern, address))


def extract_number(address, label):
    pattern = (
        r"\b" + label +
        r"\.?\s*[:\-]?\s*0*(\d+)\b"
    )
    match = re.search(pattern, address, re.I)
    return match.group(1) if match else None


def map_address(full_address):
    if not full_address or not str(full_address).strip():
        return None

    address = normalize(full_address)
    regions = load_regions()

    matches = {
        level: [
            region for region in regions.values()
            if region["level"] == level
            and region["normalized"]
            and contains_name(address, region["normalized"])
        ]
        for level in (1, 2, 3, 4)
    }

    valid_paths = {}

    for village in matches[4]:
        district = regions.get(village["parent"])
        if not district or district["level"] != 3:
            continue

        city = regions.get(district["parent"])
        if not city or city["level"] != 2:
            continue

        province = regions.get(city["parent"])
        if not province or province["level"] != 1:
            continue

        if (
            district in matches[3]
            and city in matches[2]
            and province in matches[1]
        ):
            key = (
                province["code"],
                city["code"],
                district["code"],
                village["code"]
            )
            valid_paths[key] = {
                "province": province,
                "city": city,
                "district": district,
                "village": village
            }

    if len(valid_paths) != 1:
        return None

    path = next(iter(valid_paths.values()))

    rt = extract_number(str(full_address), "RT")
    rw = extract_number(str(full_address), "RW")

    postal = re.search(
        r"\b(\d{5})\b",
        str(full_address)
    )

    return {
        "province": path["province"]["name"],
        "province_code": path["province"]["code"],
        "city": path["city"]["name"],
        "city_code": path["city"]["code"],
        "district": path["district"]["name"],
        "district_code": path["district"]["code"],
        "village": path["village"]["name"],
        "village_code": path["village"]["code"],
        "rt": rt,
        "rw": rw,
        "postal_code": postal.group(1) if postal else None
    }
