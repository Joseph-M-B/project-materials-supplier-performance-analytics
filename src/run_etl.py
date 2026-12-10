from src.extract import extract_all
from src.load import load_all
from src.transform import transform_all
from src.validate import validate_all


def main():
    print("STEP 1: Extract")
    raw = extract_all()

    print("\nSTEP 2: Validate")
    clean, checks = validate_all(raw)
    for name, count in checks:
        print(f"{name:<40} {count:>4}")

    print("\nSTEP 3: Transform")
    transformed = transform_all(clean)

    print("\nSTEP 4: Load")
    load_all(transformed)

    print("\nETL completed successfully.")


if __name__ == "__main__":
    main()