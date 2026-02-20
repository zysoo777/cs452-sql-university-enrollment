import os
import json
import sqlite3
from dotenv import load_dotenv
from openai import OpenAI

DB_PATH = "aidb.sqlite"
MODEL = "gpt-4o-mini"

def load_schema(conn: sqlite3.Connection) -> str:
    # Build a readable schema string for the model
    cur = conn.cursor()
    cur.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name;")
    tables = [r[0] for r in cur.fetchall()]

    lines = []
    for t in tables:
        lines.append(f"TABLE {t}:")
        cur.execute(f"PRAGMA table_info({t});")
        cols = cur.fetchall()
        for _, name, coltype, notnull, dflt, pk in cols:
            lines.append(f"  - {name} {coltype}{' PRIMARY KEY' if pk else ''}{' NOT NULL' if notnull else ''}")
        cur.execute(f"PRAGMA foreign_key_list({t});")
        fks = cur.fetchall()
        if fks:
            lines.append("  FOREIGN KEYS:")
            for fk in fks:
                # fk columns: (id, seq, table, from, to, on_update, on_delete, match)
                lines.append(f"    - {fk[3]} -> {fk[2]}.{fk[4]} (ON UPDATE {fk[5]}, ON DELETE {fk[6]})")
        lines.append("")
    return "\n".join(lines).strip()

def run_sql(conn: sqlite3.Connection, sql: str):
    cur = conn.cursor()
    cur.execute(sql)
    rows = cur.fetchall()
    col_names = [d[0] for d in cur.description] if cur.description else []
    rows = [list(r) for r in rows]
    return col_names, rows

def ask_for_sql(client: OpenAI, schema_text: str, question: str) -> str:
    system = (
        "You are a helpful assistant that writes SQLite SQL.\n"
        "Return ONLY valid SQL (no markdown, no explanation).\n"
        "Rules:\n"
        "- Use only tables/columns that exist in the schema.\n"
        "- Prefer SELECT queries.\n"
        "- If user asks for a change, write the appropriate SQL.\n"
    )

    user = f"""SCHEMA:
{schema_text}

QUESTION:
{question}
"""

    resp = client.chat.completions.create(
        model=MODEL,
        messages=[
            {"role": "system", "content": system},
            {"role": "user", "content": user},
        ],
        temperature=0,
    )
    return resp.choices[0].message.content.strip().strip(";") + ";"

def ask_for_answer(client: OpenAI, question: str, sql: str, columns, rows) -> str:
    system = "Explain query results in simple, friendly English. Be concise."
    payload = {
        "question": question,
        "sql": sql,
        "columns": columns,
        "rows": rows,
    }

    resp = client.chat.completions.create(
        model=MODEL,
        messages=[
            {"role": "system", "content": system},
            {"role": "user", "content": "Here are the results:\n" + json.dumps(payload, ensure_ascii=False)},
        ],
        temperature=0.2,
    )
    return resp.choices[0].message.content.strip()

def main():
    load_dotenv()

    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        print("OPENAI_API_KEY is missing. Put it in .env like: OPENAI_API_KEY=your_key_here")
        return

    if not os.path.exists(DB_PATH):
        print(f"Database file not found: {DB_PATH}")
        print("Make sure aidb.sqlite exists in this folder.")
        return

    client = OpenAI(api_key=api_key)

    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row

    schema_text = load_schema(conn)

    print("Natural Language → SQL (SQLite)")
    print(f"DB: {DB_PATH}")
    print("Type 'exit' to quit.\n")

    while True:
        question = input("Ask: ").strip()
        if question.lower() in ("exit", "quit"):
            break
        if not question:
            continue

        try:
            sql = ask_for_sql(client, schema_text, question)
            columns, rows = run_sql(conn, sql)

            print("\nSQL:")
            print(sql)

            print("\nResult:")
            if not rows:
                print("(no rows)")
            else:
                # print up to 10 rows
                print("|".join(columns))
                for r in rows[:10]:
                    print("|".join(str(v) for v in r))
                if len(rows) > 10:
                    print(f"... ({len(rows)} rows total)")

            answer = ask_for_answer(client, question, sql, columns, rows)
            print("\nAnswer:")
            print(answer)
            print("\n" + "-" * 40 + "\n")

        except Exception as e:
            print("\nError:")
            print(e)
            print("\nTip: try a simpler question or check your schema.")
            print("\n" + "-" * 40 + "\n")

    conn.close()

if __name__ == "__main__":
    main()