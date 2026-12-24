"""Creates made-up CSV exports of the 8 store tables (same columns as sql/01_schema.sql).

The files are deliberately a little messy, as if two overlapping exports were joined:
some rows are repeated, and some city names have stray spaces or odd capitals.
The Silver step in Databricks cleans this up. Same seed = same files every time.
"""
import csv, random
from datetime import datetime, timedelta
from pathlib import Path

random.seed(42)
OUT = Path(__file__).parent / "raw"
OUT.mkdir(exist_ok=True)

FIRST = "Riya Kabir Ananya Arjun Meera Rohan Isha Vikram Neha Aditya Sana Dev Tara Nikhil Pooja Imran".split()
LAST = "Sharma Mehta Rao Khan Iyer Das Patel Singh Nair Bose Gill Joshi".split()
CITIES = [("Bengaluru", "560001"), ("Mumbai", "400050"), ("Delhi", "110001"), ("Chennai", "600002"),
          ("Kolkata", "700016"), ("Hyderabad", "500001"), ("Pune", "411001"), ("Jaipur", "302001")]
CITY_WEIGHTS = [22, 20, 18, 11, 9, 10, 7, 3]
PARENTS = {"Electronics": ["Mobiles", "Audio", "Computer Accessories"],
           "Books": ["Textbooks", "Fiction"], "Home": ["Kitchen", "Decor"]}
PRODUCTS = {
    "Mobiles": [("Phone X", 19999), ("Phone Lite", 11999), ("Phone Pro", 42999)],
    "Audio": [("Wireless Earbuds", 2499), ("Bluetooth Speaker", 1799), ("Headphones", 3499)],
    "Computer Accessories": [("Keyboard", 1299), ("Mouse", 699), ("Laptop Stand", 1499), ("Webcam", 2199)],
    "Textbooks": [("DBMS Textbook", 650), ("Python Textbook", 799), ("Statistics Textbook", 720)],
    "Fiction": [("Mystery Novel", 349), ("Science Fiction Novel", 399)],
    "Kitchen": [("Mixer Grinder", 3299), ("Water Bottle", 499), ("Knife Set", 899)],
    "Decor": [("Table Lamp", 1199), ("Wall Clock", 799)],
}
START, END = datetime(2025, 1, 1), datetime(2026, 12, 20)
fmt = lambda d: d.strftime("%Y-%m-%d %H:%M:%S")


def save(name, header, rows, repeats=0):
    rows = rows + random.sample(rows, repeats)
    with open(OUT / f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)


def messy(city):
    return random.choices([city, f" {city} ", city.upper(), city.lower()], [88, 4, 4, 4])[0]


customers, phones, addresses, joined, n_addr = [], [], [], {}, {}
for cid in range(1, 251):
    fn, ln = random.choice(FIRST), random.choice(LAST)
    joined[cid] = datetime(2024, 1, 1) + timedelta(minutes=random.randint(0, 800 * 1440))
    customers.append([cid, fn, ln, f"{fn}.{ln}{cid}@example.com".lower(), fmt(joined[cid])])
    for k in range(random.choice([0, 1, 1, 2])):
        phones.append([cid, f"555-{cid:03d}{k}"])
    n_addr[cid] = random.choice([1, 1, 2])
    for no in range(1, n_addr[cid] + 1):
        city, pin = random.choices(CITIES, CITY_WEIGHTS)[0]
        addresses.append([cid, no, f"{random.randint(1, 200)} Main Road", messy(city), pin])

categories, cat_id = [], {}
for name in PARENTS:
    cat_id[name] = len(categories) + 1
    categories.append([cat_id[name], name, ""])
for parent, subs in PARENTS.items():
    for name in subs:
        cat_id[name] = len(categories) + 1
        categories.append([cat_id[name], name, cat_id[parent]])

products = []
for cat, items in PRODUCTS.items():
    for name, price in items:
        pid = len(products) + 1
        products.append([pid, name, f"{price:.2f}", random.randint(0, 200), f"products/{pid}.jpg", cat_id[cat]])

orders, items, payments = [], [], []
weights = [1 / (1 + float(p[2]) / 3000) for p in products]
for oid in range(1, 3001):
    cid = random.randint(1, 250)
    first = max(START, joined[cid])                          # no orders before signing up
    when = first + timedelta(seconds=random.randint(0, int((END - first).total_seconds())))
    recent = (END - when).days < 7
    status = random.choices(["PENDING", "PAID", "SHIPPED"], [3, 4, 3])[0] if recent else \
        random.choices(["DELIVERED", "CANCELLED"], [92, 8])[0]
    orders.append([oid, fmt(when), status, cid, random.randint(1, n_addr[cid])])
    total, chosen = 0, set(random.choices(range(len(products)), weights, k=random.choice([1, 1, 2, 3])))
    for i in sorted(chosen):
        qty = random.choice([1, 1, 1, 2, 3])
        price = round(float(products[i][2]) * random.choice([1, 1, 0.9]), 2)   # sometimes 10% off
        items.append([oid, products[i][0], qty, f"{price:.2f}"])
        total += qty * price
    if status in ("PAID", "SHIPPED", "DELIVERED"):
        payments.append([len(payments) + 1, oid, random.choices(["UPI", "CARD", "COD", "NETBANK"], [50, 25, 18, 7])[0],
                         f"{total:.2f}", fmt(when + timedelta(minutes=2))])

save("customer", ["customer_id", "first_name", "last_name", "email", "created_at"], customers, 5)
save("customer_phone", ["customer_id", "phone"], phones)
save("address", ["customer_id", "address_no", "street", "city", "pincode"], addresses)
save("category", ["category_id", "name", "parent_id"], categories)
save("product", ["product_id", "name", "price", "stock_qty", "image_key", "category_id"], products)
save("orders", ["order_id", "order_date", "status", "customer_id", "address_no"], orders, 40)
save("order_item", ["order_id", "product_id", "quantity", "unit_price"], items, 60)
save("payment", ["payment_id", "order_id", "method", "amount", "paid_at"], payments, 30)
print("CSV files written to", OUT)
