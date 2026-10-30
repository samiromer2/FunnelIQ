"""Download the two Olist datasets from Kaggle into data/raw/.

Both are public, so no Kaggle account or API key is needed.
Run from the repo root:  python scripts/download_data.py
"""

import io
import urllib.request
import zipfile
from pathlib import Path

RAW = Path(__file__).resolve().parent.parent / "data" / "raw"
URL = "https://www.kaggle.com/api/v1/datasets/download/olistbr/{}"

# Kaggle slug -> folder under data/raw/
DATASETS = {
    "marketing-funnel-olist": "marketing_funnel",  # leads (MQLs) + closed deals
    "brazilian-ecommerce": "ecommerce",            # orders, items, sellers, ...
}


def main() -> None:
    for slug, folder in DATASETS.items():
        target = RAW / folder
        target.mkdir(parents=True, exist_ok=True)
        print(f"Downloading {slug} ...")
        with urllib.request.urlopen(URL.format(slug)) as resp:
            data = resp.read()
        with zipfile.ZipFile(io.BytesIO(data)) as zf:
            zf.extractall(target)
            for name in zf.namelist():
                print(f"  {folder}/{name}")
    print(f"Done. Files are in {RAW}")


if __name__ == "__main__":
    main()
