import { access, readFile } from "node:fs/promises";

const requiredFiles = [
  "web/package.json",
  "web/src/app/page.tsx",
  "mobile/pubspec.yaml",
  "mobile/lib/main.dart",
  "backend/supabase/migrations/202612060001_initial_schema.sql",
  ".env.example",
];

const missing = [];
for (const path of requiredFiles) {
  try {
    await access(new URL(`../${path}`, import.meta.url));
  } catch {
    missing.push(path);
  }
}
if (missing.length) {
  console.error(`Missing project files: ${missing.join(", ")}`);
  process.exitCode = 1;
} else {
  const migration = await readFile(new URL("../backend/supabase/migrations/202612060001_initial_schema.sql", import.meta.url), "utf8");
  const requiredTables = ["profiles", "stores", "orders", "messages", "ai_ad_generations", "admin_activity_logs"];
  const missingTables = requiredTables.filter((name) => !migration.includes(`create table public.${name} (`));
  if (missingTables.length) {
    console.error(`Missing expected database tables: ${missingTables.join(", ")}`);
    process.exitCode = 1;
  } else {
    console.log("DropCENI structure and core database tables are present.");
  }
}
