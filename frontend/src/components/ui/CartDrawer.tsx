"use client";

import { useEffect } from "react";
import Link from "next/link";
import { X, Minus, Plus, ShoppingBag, Trash2, ArrowRight } from "lucide-react";
import { useCartStore } from "@/store/cartStore";
import { useAuthStore } from "@/store/authStore";
import { formatPrice } from "@/lib/utils";

export function CartDrawer() {
  const { isOpen, closeCart, guestItems, addGuestItem, removeGuestItem, updateGuestQuantity, guestSubtotal } = useCartStore();
  const { isAuthenticated } = useAuthStore();

  useEffect(() => {
    if (isOpen) document.body.style.overflow = "hidden";
    else document.body.style.overflow = "";
    return () => { document.body.style.overflow = ""; };
  }, [isOpen]);

  if (!isOpen) return null;

  const subtotal = guestSubtotal();
  const itemCount = guestItems.reduce((s, i) => s + i.quantity, 0);

  return (
    <>
      <div
        className="fixed inset-0 bg-black/40 z-50 backdrop-blur-sm"
        onClick={closeCart}
        aria-hidden
      />
      <div className="fixed top-0 right-0 h-full w-full max-w-md bg-white z-50 flex flex-col shadow-2xl animate-slide-up">
        {/* Header */}
        <div className="flex items-center justify-between px-5 py-4 border-b border-gray-100">
          <div className="flex items-center gap-2">
            <ShoppingBag className="w-5 h-5 text-brand-600" />
            <h2 className="font-bold text-gray-900">Your Cart</h2>
            {itemCount > 0 && (
              <span className="px-2 py-0.5 bg-brand-50 text-brand-700 text-xs font-semibold rounded-full">
                {itemCount} {itemCount === 1 ? "item" : "items"}
              </span>
            )}
          </div>
          <button
            onClick={closeCart}
            className="p-2 rounded-lg hover:bg-gray-100 text-gray-500 transition-colors"
            aria-label="Close cart"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Items */}
        <div className="flex-1 overflow-y-auto px-5 py-4">
          {guestItems.length === 0 ? (
            <div className="flex flex-col items-center justify-center h-full text-center py-12">
              <div className="w-16 h-16 bg-gray-100 rounded-2xl flex items-center justify-center mb-4">
                <ShoppingBag className="w-7 h-7 text-gray-400" />
              </div>
              <p className="font-semibold text-gray-900 mb-1">Your cart is empty</p>
              <p className="text-sm text-gray-400 mb-6">Add items to get started.</p>
              <button
                onClick={closeCart}
                className="btn btn-md btn-primary"
              >
                <Link href="/products">Browse Products</Link>
              </button>
            </div>
          ) : (
            <ul className="space-y-4">
              {guestItems.map(({ product, quantity }) => (
                <li key={product.id} className="flex gap-4">
                  <div className="w-20 h-20 bg-gray-100 rounded-xl overflow-hidden shrink-0">
                    {/* eslint-disable-next-line @next/next/no-img-element */}
                    <img
                      src={product.primary_image_url ?? product.images?.[0]?.url ?? "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=200&auto=format&fit=crop&q=80"}
                      alt={product.title}
                      className="w-full h-full object-cover"
                    />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="font-semibold text-gray-900 text-sm leading-snug truncate">{product.title}</p>
                    <p className="text-brand-600 font-bold text-sm mt-0.5">
                      {formatPrice(product.effective_price)}
                    </p>
                    <div className="flex items-center justify-between mt-2">
                      <div className="flex items-center border border-gray-200 rounded-lg overflow-hidden">
                        <button
                          onClick={() => updateGuestQuantity(product.id, quantity - 1)}
                          className="p-1.5 hover:bg-gray-50 text-gray-500 transition-colors"
                          aria-label="Decrease quantity"
                        >
                          <Minus className="w-3 h-3" />
                        </button>
                        <span className="px-3 py-1 text-sm font-semibold text-gray-900 min-w-[2rem] text-center">
                          {quantity}
                        </span>
                        <button
                          onClick={() => addGuestItem(product, 1)}
                          className="p-1.5 hover:bg-gray-50 text-gray-500 transition-colors"
                          aria-label="Increase quantity"
                        >
                          <Plus className="w-3 h-3" />
                        </button>
                      </div>
                      <button
                        onClick={() => removeGuestItem(product.id)}
                        className="p-1.5 text-gray-400 hover:text-red-500 transition-colors rounded-lg hover:bg-red-50"
                        aria-label="Remove item"
                      >
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </div>

        {/* Footer */}
        {guestItems.length > 0 && (
          <div className="border-t border-gray-100 px-5 py-5 space-y-4">
            <div className="space-y-2">
              <div className="flex justify-between text-sm text-gray-500">
                <span>Subtotal</span>
                <span className="font-semibold text-gray-900">{formatPrice(subtotal)}</span>
              </div>
              <div className="flex justify-between text-xs text-gray-400">
                <span>Shipping &amp; taxes calculated at checkout</span>
              </div>
            </div>
            <div className="space-y-2">
              {isAuthenticated ? (
                <Link
                  href="/checkout"
                  onClick={closeCart}
                  className="btn btn-md btn-primary w-full justify-center"
                >
                  Checkout <ArrowRight className="w-4 h-4" />
                </Link>
              ) : (
                <>
                  <Link
                    href="/auth/login"
                    onClick={closeCart}
                    className="btn btn-md btn-primary w-full justify-center"
                  >
                    Sign in to Checkout
                  </Link>
                  <p className="text-xs text-center text-gray-400">
                    Or{" "}
                    <Link href="/auth/register" className="text-brand-600 font-semibold hover:underline" onClick={closeCart}>
                      create an account
                    </Link>
                  </p>
                </>
              )}
              <button
                onClick={closeCart}
                className="btn btn-md btn-secondary w-full justify-center"
              >
                Continue Shopping
              </button>
            </div>
          </div>
        )}
      </div>
    </>
  );
}
