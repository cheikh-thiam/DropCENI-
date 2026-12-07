import { notFound } from "next/navigation";
import Link from "next/link";
import Image from "next/image";
import { getSupabaseEnv } from "@/lib/supabase/env";
import { createSupabaseServerClient } from "@/lib/supabase/server";

type StoreProduct = {
  store_id: string;
  store_name: string;
  store_slug: string;
  primary_color: string;
  product_id: string;
  product_name: string;
  product_description: string;
  product_price: number;
  product_images: string[];
};

export default async function PublicStorePage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const env = getSupabaseEnv();
  const supabase = await createSupabaseServerClient();
  if (!env || !supabase) {
    return <main className="public-store"><p>Cette boutique n’est pas disponible pour le moment.</p></main>;
  }
  const { data, error } = await supabase.rpc("storefront_products", { store_slug: slug });
  if (error) throw new Error("Impossible de charger cette boutique.");
  const products = (data ?? []) as StoreProduct[];
  if (!products.length) notFound();
  const store = products[0];
  return <main className="public-store" style={{ "--store-color": store.primary_color } as React.CSSProperties}>
    <header className="public-store-header"><Link href="/" className="public-store-brand">{store.store_name}</Link><span>Propulsé par DropCENI</span></header>
    <section className="public-store-content">
      <div className="public-store-title"><span className="eyebrow">BOUTIQUE EN LIGNE</span><h1>{store.store_name}</h1><p>Découvrez notre sélection de produits.</p></div>
      <div className="public-product-grid">{products.map((product) => <article className="public-product" key={product.product_id}>
        {product.product_images?.[0] ? <div className="public-product-media"><Image src={product.product_images[0]} alt={product.product_name} fill sizes="(max-width: 640px) 50vw, 25vw" unoptimized /></div> : <div className="product-placeholder">D</div>}
        <h2>{product.product_name}</h2><p>{product.product_description}</p>
        <strong>{new Intl.NumberFormat("fr-SN").format(Number(product.product_price))} FCFA</strong>
      </article>)}</div>
    </section>
  </main>;
}
