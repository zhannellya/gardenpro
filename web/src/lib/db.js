import { mkdir, readdir, readFile } from "node:fs/promises";
import path from "node:path";
import { PGlite } from "@electric-sql/pglite";
import pg from "pg";

const databaseUrl = process.env.DATABASE_URL?.trim() ?? "";
let pool;

export async function sql(text, params = []) {
  if (databaseUrl !== "") {
    pool ??= new pg.Pool({ connectionString: databaseUrl, max: 5 });
    return (await pool.query(text, params)).rows;
  }
  if (!globalThis.__gardenproDb) {
    globalThis.__gardenproDb = startLocal().catch((error) => {
      globalThis.__gardenproDb = undefined;
      throw error;
    });
  }
  return (await (await globalThis.__gardenproDb).query(text, params)).rows;
}

async function startLocal() {
  const dataDir = path.join(process.cwd(), ".data", "pglite");
  await mkdir(dataDir, { recursive: true });
  const db = new PGlite(dataDir);
  const existing = await db.query("SELECT to_regclass('public.products') AS name");
  if (existing.rows[0]?.name) return db;
  const files = (await readdir("migrations").catch(() => []))
    .filter((file) => file.endsWith(".sql"))
    .sort();
  for (const file of files) {
    await db.exec(await readFile(`migrations/${file}`, "utf8"));
  }
  return db;
}
