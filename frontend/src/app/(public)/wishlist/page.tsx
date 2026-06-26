"use client";

import { useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import { Heart, Trash2, ShoppingCart, ArrowRight } from "lucide-react";
import toast from "react-hot-toast";
import type { Metadata } from "next";
import api from "@/lib/api";
import { useAuthStore } from "@/store/authStore";
import { useCartStore } from "@/store/cartStore";
import { formatPrice } from "@/lib/utils";
import type { Product } from "@/types/product";

interface WishlistItem {
  id: string;
  product_id: string;
  product: {
    id: string;
    title: string;
    slug: string;
    price: number;
    primary_image_url?: string | null;
    is_in_stock: boolean;
    is_featured: boolean;
  } | null;
}

interface WishlistResponse {
  items: WishlistItem[];
  total: number;
}

export default function WishlistPage() {
  const router = useRouter();
  const qc = useQueryClient();
  const { isAuthenticated } = useAuthStore();
  const { addGuestItem, openCart } = useCartStore();

  useEffect(() => {
    if (!isAuthenticated) router.push("/auth/login");
  }, [isAuthenticated, router]);

  const { data, isLoading } = useQuery<WishlistResponse>({
    queryKey: ["wishlist"],
    queryFn: () => api.get("/wishlist").then((r) => r.data),
    enabled: isAuthenticated,
  });

  const removeItem = useMutation({
    mutationFn: (productId: string) => api.delete(`/wishlist/${productId}`),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["wishlist"] });
      toast.success("Removed from wishlist");
    },
    onError: () => toast.error("Failed to remove item"),
  });

  const handleAddToCart = (item: WishlistItem) => {
    if (!item.product) return;
    const product: Product = {
      id: item.product.id,
      title: item.product.title,
      slug: item.product.slug,
      sku: "",
      price: item.product.price,
      effective_price: item.product.price,
      stock: item.product.is_in_stock ? 1 : 0,
      available_stock: item.product.is_in_stock ? 1 : 0,
      is_in_stock: item.product.is_in_stock,
      is_featured: item.product.is_featured,
      images: item.product.primary_image_url ? [{ url: item.product.primary_image_url }] : [],
      variants: {},
      status: "active",
      primary_image_url: item.product.primary_image_url ?? null,
      created_at: new Date().toISOString(),
    };
    addGuestItem(product);
    openCart();
    toast.success("Added to cart");
  };

  if (!isAuthenticated) return null;

  return (
    <div className="min-h-screen bg-white">
      <div className="border-b border-gray-100">
        <div className="max-w-screen-xl mx-auto px-6 lg:px-10 py-3 flex items-center gap-2 text-xs text-gray-400">
          <Link href="/" className="hover:text-gray-600">Home</Link>
          <span>/</span>
          <span className="text-gray-700 font-medium">Wishlist</span>
        </div>
      </div>

      <div className="max-w-screen-xl mx-auto px-6 lg:px-10 py-10">
        <div className="flex items-center gap-3 mb-8">
          <div className="w-10 h-10 bg-rose-50 rounded-xl flex items-center justify-center">
            <Heart className="w-5 h-5 text-rose-500 fill-rose-500" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-gray-900">My Wishlist</h1>
            {data && (
              <p className="text-sm text-gray-500 mt-0.5">
                {data.total} {data.total === 1 ? "item" : "items"} saved
              </p>
            )}
          </div>
        </div>

        {isLoading ? (
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-5">
            {[...Array(4)].map((_, i) => (
              <div key={i} className="animate-pulse">
                <div className="aspect-square bg-gray-100 rounded-2xl mb-3" />
                <div className="h-4 bg-gray-100 rounded w-3/4 mb-2" />
                <div className="h-4 bg-gray-100 rounded w-1/2" />
              </div>
            ))}
          </div>
        ) : !data?.items.length ? (
          <div className="flex flex-col items-center justify-center py-24 text-center">
            <div className="w-20 h-20 bg-rose-50 rounded-3xl flex items-center justify-center mb-6">
              <Heart className="w-9 h-9 text-rose-300" />
            </div>
            <h2 className="text-xl font-bold text-gray-900 mb-2">Nothing saved yet</h2>
            <p className="text-gray-400 text-sm mb-8 max-w-xs">
              Browse our products and click the heart icon to save items you love.
            </p>
            <Link href="/products" className="btn btn-md btn-primary">
              Explore Products <ArrowRight className="w-4 h-4" />
            </Link>
          </div>
        ) : (
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-5">
            {data.items.map((item) => {
              const p = item.product;
              if (!p) return null;
              return (
                <div key={item.id} className="group bg-white rounded-2xl border border-gray-100 hover:border-brand-200 hover:shadow-lg transition-all duration-200 overflow-hidden">
                  <div className="relative aspect-square overflow-hidden bg-gray-100">
                    <Link href={`/products/${p.slug}`}>
                      {/* eslint-disable-next-line @next/next/no-img-element */}
                      <img
                        src={p.primary_image_url ?? "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&auto=format&fit=crop&q=80"}
                        alt={p.title}
                        className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                      />
                    </Link>
                    <button
                      onClick={() => removeItem.mutate(p.id)}
                      disabled={removeItem.isPending}
                      className="absolute top-3 right-3 w-8 h-8 bg-white/90 backdrop-blur rounded-full flex items-center justify-center text-rose-500 hover:bg-rose-50 transition-colors shadow-sm"
                      aria-label="Remove from wishlist"
                    >
                      <Trash2 className="w-3.5 h-3.5" />
                    </button>
                    {!p.is_in_stock && (
                      <div className="absolute inset-0 bg-black/40 flex items-center justify-center">
                        <span className="px-3 py-1 bg-white text-gray-900 text-xs font-semibold rounded-full">Out of Stock</span>
                      </div>
                    )}
                  </div>
                  <div className="p-4">
                    <Link href={`/products/${p.slug}`}>
                      <p className="font-semibold text-gray-900 text-sm leading-snug hover:text-brand-600 transition-colors line-clamp-2">
                        {p.title}
                      </p>
                    </Link>
                    <p className="text-brand-600 font-bold text-sm mt-1.5">{formatPrice(p.price)}</p>
                    <button
                      onClick={() => handleAddToCart(item)}
                      disabled={!p.is_in_stock}
                      className="mt-3 w-full flex items-center justify-center gap-2 py-2 px-3 bg-brand-50 hover:bg-brand-100 text-brand-700 text-xs font-semibold rounded-xl transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                    >
                      <ShoppingCart className="w-3.5 h-3.5" />
                      Add to Cart
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
