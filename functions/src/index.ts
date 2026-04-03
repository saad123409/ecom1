/**
 * Shopistr Cloud Functions
 * 
 * Handles Razorpay payment integration for secure server-side order creation
 * and payment verification.
 */

import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import Razorpay from 'razorpay';
import * as crypto from 'crypto';
import { v4 as uuidv4 } from 'uuid';

// Initialize Firebase Admin
admin.initializeApp();

// Firestore reference
const db = admin.firestore();

// Razorpay configuration from environment variables (.env file)
// Using process.env instead of deprecated functions.config() (stops working March 2026)
function getRazorpayConfig() {
  return {
    key_id: process.env.RAZORPAY_KEY_ID || '',
    key_secret: process.env.RAZORPAY_KEY_SECRET || '',
    webhook_secret: process.env.RAZORPAY_WEBHOOK_SECRET || process.env.RAZORPAY_KEY_SECRET || '',
  };
}

// Lazily initialized Razorpay instance (created at runtime, not deploy time)
let _razorpay: Razorpay | null = null;
function getRazorpay(): Razorpay {
  if (!_razorpay) {
    const config = getRazorpayConfig();
    _razorpay = new Razorpay({
      key_id: config.key_id,
      key_secret: config.key_secret,
    });
  }
  return _razorpay;
}

/**
 * Create a Razorpay order
 * 
 * Securely creates a Razorpay order on the server side.
 * This prevents price manipulation from the client.
 */
export const createRazorpayOrder = functions.https.onCall(async (data, context) => {
  // Verify authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated to create an order'
    );
  }

  const { cartItems, shippingAddress, shippingMethod = 'standard', couponCode } = data;

  // Validate input
  if (!cartItems || cartItems.length === 0) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Cart cannot be empty'
    );
  }

  if (!shippingAddress) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Shipping address is required'
    );
  }

  try {
    const userId = context.auth.uid;
    
    // Calculate order amount from database (server-side verification)
    let subtotal = 0;
    const orderItems: OrderItem[] = [];

    for (const item of cartItems) {
      const productDoc = await db.collection('products').doc(item.productId).get();
      
      if (!productDoc.exists) {
        throw new functions.https.HttpsError(
          'not-found',
          `Product ${item.productId} not found`
        );
      }

      const product = productDoc.data()!;
      
      // Check stock
      if (product.stock < item.quantity) {
        throw new functions.https.HttpsError(
          'failed-precondition',
          `Insufficient stock for ${product.name}`
        );
      }

      // Get effective price
      let price = product.price;
      if (product.discountPercentage) {
        price = product.price * (1 - product.discountPercentage / 100);
      }

      // Handle variant pricing
      if (item.variantId && product.variants) {
        const variant = product.variants.find((v: any) => v.id === item.variantId);
        if (variant) {
          price = variant.price;
        }
      }

      subtotal += price * item.quantity;

      orderItems.push({
        productId: item.productId,
        productName: product.name,
        variantId: item.variantId || null,
        variantName: item.variantName || null,
        imageUrl: product.images?.[0] || '',
        price: price,
        quantity: item.quantity,
        totalPrice: price * item.quantity,
      });
    }

    // Calculate shipping
    let shippingCost = 50; // Default standard shipping
    if (shippingMethod === 'express') {
      shippingCost = 150;
    } else if (shippingMethod === 'same_day') {
      shippingCost = 300;
    }

    // Free shipping for orders above threshold
    if (subtotal >= 999) {
      shippingCost = 0;
    }

    // Apply coupon if provided
    let discount = 0;
    if (couponCode) {
      const couponQuery = await db.collection('coupons')
        .where('code', '==', couponCode.toUpperCase())
        .where('isActive', '==', true)
        .limit(1)
        .get();

      if (!couponQuery.empty) {
        const coupon = couponQuery.docs[0].data();
        const now = admin.firestore.Timestamp.now();

        // Validate coupon
        if (coupon.validFrom.toMillis() <= now.toMillis() &&
            coupon.validUntil.toMillis() >= now.toMillis() &&
            (coupon.usageLimit === null || coupon.usageCount < coupon.usageLimit) &&
            subtotal >= (coupon.minOrderAmount || 0)) {
          
          if (coupon.type === 'percentage') {
            discount = subtotal * (coupon.value / 100);
            if (coupon.maxDiscount && discount > coupon.maxDiscount) {
              discount = coupon.maxDiscount;
            }
          } else {
            discount = coupon.value;
          }
        }
      }
    }

    // Calculate total
    const total = Math.round((subtotal + shippingCost - discount) * 100); // Convert to paise

    // Generate order number
    const orderNumber = `SHP${Date.now().toString(36).toUpperCase()}${uuidv4().substring(0, 4).toUpperCase()}`;

    // Create Razorpay order
    const razorpayOrder = await getRazorpay().orders.create({
      amount: total,
      currency: 'INR',
      receipt: orderNumber,
      notes: {
        userId: userId,
        orderNumber: orderNumber,
      },
    });

    // Create pending order in Firestore
    const orderRef = db.collection('orders').doc();
    const order = {
      id: orderRef.id,
      orderNumber: orderNumber,
      uid: userId,
      userId: userId,
      items: orderItems,
      shippingAddress: shippingAddress,
      shippingMethod: shippingMethod || 'standard',
      shippingCost: shippingCost,
      subtotal: subtotal,
      discountAmount: discount,
      couponCode: couponCode || null,
      totalAmount: total / 100, // Convert back to rupees
      paymentMethod: 'razorpay',
      paymentStatus: 'pending',
      razorpayOrderId: razorpayOrder.id,
      status: 'pending',
      timeline: [
        {
          title: 'Order Placed',
          description: 'Your order has been placed',
          timestamp: new Date().toISOString(),
        },
      ],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await orderRef.set(order);

    return {
      success: true,
      orderId: razorpayOrder.id,
      orderNumber: orderNumber,
      razorpayOrderId: razorpayOrder.id,
      amount: total,
      currency: 'INR',
      keyId: getRazorpayConfig().key_id,
    };

  } catch (error: any) {
    console.error('Error creating Razorpay order:', error);
    throw new functions.https.HttpsError(
      'internal',
      error.message || 'Failed to create order'
    );
  }
});

/**
 * Verify Razorpay payment
 * 
 * Securely verifies the payment signature from Razorpay
 * and updates the order status.
 */
export const verifyRazorpayPayment = functions.https.onCall(async (data, context) => {
  // Verify authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated to verify payment'
    );
  }

  const { orderId, razorpayOrderId, razorpayPaymentId, razorpaySignature } = data;

  // Validate input
  if (!orderId || !razorpayOrderId || !razorpayPaymentId || !razorpaySignature) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Missing required payment details'
    );
  }

  try {
    // Verify signature
    const body = razorpayOrderId + '|' + razorpayPaymentId;
    const expectedSignature = crypto
      .createHmac('sha256', getRazorpayConfig().key_secret)
      .update(body)
      .digest('hex');

    if (expectedSignature !== razorpaySignature) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Invalid payment signature'
      );
    }

    // Get order and verify ownership
    const orderRef = db.collection('orders').doc(orderId);
    const orderDoc = await orderRef.get();

    if (!orderDoc.exists) {
      throw new functions.https.HttpsError(
        'not-found',
        'Order not found'
      );
    }

    const order = orderDoc.data()!;

    if (order.userId !== context.auth.uid) {
      throw new functions.https.HttpsError(
        'permission-denied',
        'You do not have permission to verify this order'
      );
    }

    if (order.razorpayOrderId !== razorpayOrderId) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Order ID mismatch'
      );
    }

    // Update order status
    await orderRef.update({
      razorpayPaymentId: razorpayPaymentId,
      paymentStatus: 'paid',
      status: 'confirmed',
      timeline: admin.firestore.FieldValue.arrayUnion({
        title: 'Payment Confirmed',
        description: 'Your payment has been confirmed',
        timestamp: admin.firestore.Timestamp.now(),
      }),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Update product stock
    const batch = db.batch();
    for (const item of order.items) {
      const productRef = db.collection('products').doc(item.productId);
      batch.update(productRef, {
        stock: admin.firestore.FieldValue.increment(-item.quantity),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    // Update coupon usage if applicable
    if (order.couponCode) {
      const couponQuery = await db.collection('coupons')
        .where('code', '==', order.couponCode)
        .limit(1)
        .get();

      if (!couponQuery.empty) {
        const couponRef = couponQuery.docs[0].ref;
        batch.update(couponRef, {
          usageCount: admin.firestore.FieldValue.increment(1),
        });
      }
    }

    // Clear user's cart
    const cartRef = db.collection('carts').doc(context.auth.uid);
    batch.update(cartRef, {
      items: [],
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    await batch.commit();

    return {
      success: true,
      orderId: orderId,
      orderNumber: order.orderNumber,
      message: 'Payment verified successfully',
    };

  } catch (error: any) {
    console.error('Error verifying payment:', error);
    
    // If it's already an HttpsError, rethrow it
    if (error instanceof functions.https.HttpsError) {
      throw error;
    }
    
    throw new functions.https.HttpsError(
      'internal',
      error.message || 'Failed to verify payment'
    );
  }
});

/**
 * Handle Razorpay webhook
 * 
 * Handles payment events from Razorpay webhooks
 * for cases where client-side verification fails.
 */
export const razorpayWebhook = functions.https.onRequest(async (req, res) => {
  // Only allow POST
  if (req.method !== 'POST') {
    res.status(405).send('Method Not Allowed');
    return;
  }

  try {
    // Verify webhook signature using environment variable
    const webhookSecret = getRazorpayConfig().webhook_secret;
    const receivedSignature = req.headers['x-razorpay-signature'] as string;
    
    const expectedSignature = crypto
      .createHmac('sha256', webhookSecret)
      .update(JSON.stringify(req.body))
      .digest('hex');

    if (receivedSignature !== expectedSignature) {
      console.error('Invalid webhook signature');
      res.status(400).send('Invalid signature');
      return;
    }

    const event = req.body;
    console.log('Webhook event:', event.event);

    if (event.event === 'payment.captured') {
      const payment = event.payload.payment.entity;
      const razorpayOrderId = payment.order_id;

      // Find and update order
      const ordersQuery = await db.collection('orders')
        .where('razorpayOrderId', '==', razorpayOrderId)
        .limit(1)
        .get();

      if (!ordersQuery.empty) {
        const orderRef = ordersQuery.docs[0].ref;
        const order = ordersQuery.docs[0].data();

        if (order.paymentStatus !== 'paid') {
          await orderRef.update({
            razorpayPaymentId: payment.id,
            paymentStatus: 'paid',
            status: 'confirmed',
            timeline: admin.firestore.FieldValue.arrayUnion({
              title: 'Payment Confirmed',
              description: 'Your payment has been confirmed (webhook)',
              timestamp: admin.firestore.Timestamp.now(),
            }),
            updatedAt: admin.firestore.FieldValue.serverTimestamp(),
          });

          console.log(`Order ${order.orderNumber} payment confirmed via webhook`);
        }
      }
    } else if (event.event === 'payment.failed') {
      const payment = event.payload.payment.entity;
      const razorpayOrderId = payment.order_id;

      // Find and update order
      const ordersQuery = await db.collection('orders')
        .where('razorpayOrderId', '==', razorpayOrderId)
        .limit(1)
        .get();

      if (!ordersQuery.empty) {
        const orderRef = ordersQuery.docs[0].ref;
        await orderRef.update({
          paymentStatus: 'failed',
          paymentError: payment.error_description || 'Payment failed',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }

    res.status(200).send('OK');
  } catch (error) {
    console.error('Webhook error:', error);
    res.status(500).send('Internal Server Error');
  }
});

/**
 * Update order status (Admin only)
 */
export const updateOrderStatus = functions.https.onCall(async (data, context) => {
  // Verify authentication
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }

  // Check if user is admin (check admins collection)
  const adminDoc = await db.collection('admins').doc(context.auth.uid).get();
  if (!adminDoc.exists) {
    throw new functions.https.HttpsError(
      'permission-denied',
      'Only admins can update order status'
    );
  }

  const { orderId, status, note } = data;

  if (!orderId || !status) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Order ID and status are required'
    );
  }

  const validStatuses = [
    'pending', 'confirmed', 'processing', 'shipped',
    'outForDelivery', 'delivered', 'cancelled', 'returned'
  ];

  if (!validStatuses.includes(status)) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Invalid status'
    );
  }

  try {
    const orderRef = db.collection('orders').doc(orderId);
    const statusTitles: Record<string, string> = {
      pending: 'Order Pending',
      confirmed: 'Order Confirmed',
      processing: 'Processing',
      shipped: 'Shipped',
      outForDelivery: 'Out for Delivery',
      delivered: 'Delivered',
      cancelled: 'Cancelled',
      returned: 'Returned',
    };

    await orderRef.update({
      status: status,
      timeline: admin.firestore.FieldValue.arrayUnion({
        title: statusTitles[status],
        description: note || `Order status updated to ${status}`,
        timestamp: admin.firestore.Timestamp.now(),
      }),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { success: true, message: 'Order status updated' };
  } catch (error: any) {
    throw new functions.https.HttpsError(
      'internal',
      error.message || 'Failed to update order status'
    );
  }
});

// Type definitions
interface OrderItem {
  productId: string;
  productName: string;
  variantId: string | null;
  variantName: string | null;
  imageUrl: string;
  price: number;
  quantity: number;
  totalPrice: number;
}
