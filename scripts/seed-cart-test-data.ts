import { PrismaClient } from '../src/generated/client';

const prisma = new PrismaClient();

async function main() {
    console.log('--- SEEDING CART TEST DATA ---');

    // 1. Ensure categories exist
    const category = await prisma.category.upsert({
        where: { slug: 'an-uong' },
        update: {},
        create: {
            name: 'Ăn uống',
            nameEn: 'Food & Drink',
            slug: 'an-uong',
            order: 1,
        },
    });

    // 2. Add Test Products
    const products = [
        {
            name: 'Sản phẩm Test (Bình thường)',
            slug: 'cart-test-normal',
            price: 50000,
            inventory: 100,
            categoryId: category.id,
            description: 'Sản phẩm mẫu phục vụ kiểm thử giỏ hàng - Số lượng dồi dào',
        },
        {
            name: 'Sản phẩm Test (Tồn kho thấp)',
            slug: 'cart-test-low-stock',
            price: 150000,
            inventory: 2,
            categoryId: category.id,
            description: 'Sản phẩm mẫu phục vụ kiểm thử giỏ hàng - Chỉ còn 2 sản phẩm',
        },
        {
            name: 'Sản phẩm Test (Hết hàng)',
            slug: 'cart-test-out-of-stock',
            price: 200000,
            inventory: 0,
            categoryId: category.id,
            description: 'Sản phẩm mẫu phục vụ kiểm thử giỏ hàng - Đã hết hàng',
        },
    ];

    for (const p of products) {
        await prisma.product.upsert({
            where: { slug: p.slug },
            update: {
                inventory: p.inventory,
                price: p.price,
            },
            create: p,
        });
        console.log(`- Upserted: ${p.name} (Inventory: ${p.inventory})`);
    }

    console.log('--- SEEDING COMPLETE ---');
}

main()
    .catch((e) => {
        console.error(e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
