/**
 * LIKEFOOD — Seed Brands and assign to Products
 * Run: npx tsx scripts/seed-brands.ts
 */

import { PrismaClient } from "../src/generated/client";

const prisma = new PrismaClient();

const BRANDS = [
  { name: "Vinamilk", slug: "vinamilk" },
  { name: "Trung Nguyên", slug: "trung-nguyen" },
  { name: "Ba Huân", slug: "ba-huan" },
  { name: "Chinsu", slug: "chinsu" },
  { name: "Cholimex", slug: "cholimex" },
  { name: "Đà Lạt Gap", slug: "da-lat-gap" },
  { name: "Duy Anh Food", slug: "duy-anh-food" },
];

async function main() {
  console.log("🚀 Seeding Brands...\n");

  // 1. Create Brands
  for (const b of BRANDS) {
    await prisma.brand.upsert({
      where: { slug: b.slug },
      update: { name: b.name },
      create: { name: b.name, slug: b.slug, isActive: true },
    });
    console.log(`  ✅ Brand: ${b.name}`);
  }

  // 2. Fetch created brands to get IDs
  const dbBrands = await prisma.brand.findMany();
  const brandMap = new Map(dbBrands.map(b => [b.slug, b.id]));

  // 3. Assign brands to products based on name matching
  console.log("\n📦 Assigning Brands to Products...");

  const assignments = [
    { brandSlug: "vinamilk", keywords: ["Sữa", "Yogurt", "Dairies", "Vinamilk"] },
    { brandSlug: "trung-nguyen", keywords: ["Cafe", "Cà phê", "Trung Nguyên", "G7"] },
    { brandSlug: "chinsu", keywords: ["Nước mắm", "Tương ớt", "Chinsu", "Gia vị"] },
    { brandSlug: "cholimex", keywords: ["Cholimex", "Sốt", "Tương"] },
    { brandSlug: "ba-huan", keywords: ["Trứng", "Ba Huân"] },
    { brandSlug: "da-lat-gap", keywords: ["Rau", "Củ", "Quả", "Đà Lạt"] },
    { brandSlug: "duy-anh-food", keywords: ["Bánh đa", "Bánh tráng", "Duy Anh"] },
  ];

  let count = 0;
  for (const assign of assignments) {
    const brandId = brandMap.get(assign.brandSlug);
    if (!brandId) continue;

    const products = await prisma.product.findMany({
      where: {
        OR: assign.keywords.map(kw => ({ name: { contains: kw } })),
      }
    });

    for (const p of products) {
      await prisma.product.update({
        where: { id: p.id },
        data: { brandId },
      });
      console.log(`    [${assign.brandSlug}] ${p.name}`);
      count++;
    }
  }

  // 4. Assign remaining products to random brands or "LikeFood" brand if they don't match
  // For the sake of testing, I'll just assign some random products to "Vinamilk" if count is low.
  if (count < 20) {
      console.log("\n⚠️ Assignment count low, force-assigning some random products for testing...");
      const randomProducts = await prisma.product.findMany({
          where: { brandId: null },
          take: 10
      });
      const vinamilkId = brandMap.get("vinamilk");
      for (const p of randomProducts) {
          await prisma.product.update({
              where: { id: p.id },
              data: { brandId: vinamilkId },
          });
          console.log(`    [vinamilk (force)] ${p.name}`);
      }
  }

  console.log(`\n✅ Seeding complete. Assigned ${count} products.`);
  await prisma.$disconnect();
}

main().catch((e) => {
  console.error("❌ Failed:", e);
  prisma.$disconnect();
  process.exit(1);
});
