import { NextResponse } from "next/server";
import { formatTenge, isPositiveInt } from "@/lib/validation";

export async function POST(req) {
  const { quantity } = await req.json();
  const n = isPositiveInt(quantity, 1, 9999);
  if (n == null) {
    return NextResponse.json({
      ok: false,
      error: "Тек 1-ден үлкен бүтін сан енгізіңіз. 0, теріс сан және бөлшек қабылданбайды.",
    });
  }
  await new Promise((r) => setTimeout(r, 400));
  return NextResponse.json({ ok: true, total: formatTenge(n * 7500) });
}
