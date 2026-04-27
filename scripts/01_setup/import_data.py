import psycopg2
import os
import time

# Database connection parameters
DB_PARAMS = {
    "dbname": "postgres",
    "user": "postgres",
    "password": "YOUR_PASSWORD_HERE", # Replaced before GitHub push
    "host": "localhost",
    "port": "5432"
}

# The files MUST be imported in this order due to Foreign Key constraints.
# (Dimension tables first, then Fact tables)
FILES_TO_IMPORT = [
    ("aisles.csv", "aisles"),
    ("departments.csv", "departments"),
    ("products.csv", "products"),
    ("orders.csv", "orders"),
    ("order_products__prior.csv", "order_products_prior"),
    ("order_products__train.csv", "order_products_train")
]

DATA_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "data"))
DDL_SCRIPT = os.path.join(os.path.dirname(__file__), "create_tables.sql")

def init_db(conn):
    """Run the DDL script to create tables."""
    print(f"[*] Executing DDL script: {DDL_SCRIPT}")
    with conn.cursor() as cur:
        with open(DDL_SCRIPT, 'r') as f:
            cur.execute(f.read())
    conn.commit()
    print("[+] Tables initialized successfully.")

def run_import():
    try:
        # Establish connection
        print("[*] Connecting to PostgreSQL...")
        conn = psycopg2.connect(**DB_PARAMS)
        print("[+] Connected!")
        
        # Initialize tables
        init_db(conn)

        with conn.cursor() as cur:
            for filename, table_name in FILES_TO_IMPORT:
                filepath = os.path.join(DATA_DIR, filename)
                if not os.path.exists(filepath):
                    print(f"[-] ERROR: File {filepath} not found. Skipping.")
                    continue
                
                print(f"[*] Loading data into '{table_name}' from {filename}...")
                start_time = time.time()
                
                # Using COPY is orders of magnitude faster than INSERT
                with open(filepath, 'r', encoding='utf-8') as f:
                    # skip header in CSV
                    next(f)
                    cur.copy_expert(f"COPY {table_name} FROM STDIN WITH CSV", f)
                
                conn.commit()
                elapsed = time.time() - start_time
                print(f"[+] Successfully loaded {filename} in {elapsed:.2f} seconds.")

    except Exception as e:
        print(f"[-] An error occurred: {e}")
    finally:
        if 'conn' in locals() and conn is not None:
            conn.close()
            print("[*] Database connection closed.")

if __name__ == "__main__":
    run_import()
