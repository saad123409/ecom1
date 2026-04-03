/**
 * Firebase Cloud Functions for Shopistr Admin
 *
 * These functions handle:
 * - Bulk stock updates
 * - Order notifications
 * - Low stock alerts
 * - Daily analytics aggregation
 * - Admin role verification
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

const db = admin.firestore();

// =============================================================================
// ADMIN ROLE VERIFICATION
// =============================================================================

/**
 * Set admin role for a user
 * Callable function - requires superAdmin role
 */
export const setAdminRole = functions.https.onCall(async (data, context) => {
  // Verify caller is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in to manage admin roles"
    );
  }

  // Verify caller has superAdmin role
  const callerDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!callerDoc.exists || callerDoc.data()?.role !== "superAdmin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Only super admins can manage admin roles"
    );
  }

  const { userId, role, email, displayName } = data;

  if (!userId || !role) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "userId and role are required"
    );
  }

  const validRoles = ["superAdmin", "admin", "manager", "viewer"];
  if (!validRoles.includes(role)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      `Invalid role. Must be one of: ${validRoles.join(", ")}`
    );
  }

  // Set admin document
  await db.collection("admins").doc(userId).set(
    {
      email: email || null,
      displayName: displayName || null,
      role: role,
      admin: true,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      createdBy: context.auth.uid,
    },
    { merge: true }
  );

  // Set custom claim on Firebase Auth token so storage rules work
  // (storage rules cannot read Firestore, they rely on auth token claims)
  await admin.auth().setCustomUserClaims(userId, { admin: true, role: role });

  return { success: true, message: `Admin role set to ${role}` };
});

/**
 * Remove admin role from a user
 */
export const removeAdminRole = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in"
    );
  }

  const callerDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!callerDoc.exists || callerDoc.data()?.role !== "superAdmin") {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Only super admins can remove admin roles"
    );
  }

  const { userId } = data;

  if (!userId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "userId is required"
    );
  }

  // Cannot remove own role
  if (userId === context.auth.uid) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Cannot remove your own admin role"
    );
  }

  await db.collection("admins").doc(userId).delete();

  // Remove custom claim from Firebase Auth token
  await admin.auth().setCustomUserClaims(userId, { admin: false, role: null });

  return { success: true, message: "Admin role removed" };
});

// =============================================================================
// BULK STOCK OPERATIONS
// =============================================================================

interface StockUpdate {
  productId: string;
  newStock: number;
  reason?: string;
}

/**
 * Bulk update stock for multiple products
 * Callable function - requires admin role
 */
export const bulkUpdateStock = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in"
    );
  }

  // Verify admin role
  const adminDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!adminDoc.exists || !adminDoc.data()?.admin) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Admin access required"
    );
  }

  const { updates } = data as { updates: StockUpdate[] };

  if (!updates || !Array.isArray(updates) || updates.length === 0) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Updates array is required"
    );
  }

  if (updates.length > 500) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Maximum 500 updates per batch"
    );
  }

  const batch = db.batch();
  const results: { success: string[]; failed: string[] } = {
    success: [],
    failed: [],
  };

  for (const update of updates) {
    try {
      const productRef = db.collection("products").doc(update.productId);
      const productDoc = await productRef.get();

      if (!productDoc.exists) {
        results.failed.push(`${update.productId}: Product not found`);
        continue;
      }

      const previousStock = productDoc.data()?.stock || 0;

      // Update product stock
      batch.update(productRef, {
        stock: update.newStock,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Log the change
      const logRef = db.collection("inventory_logs").doc();
      batch.set(logRef, {
        productId: update.productId,
        productName: productDoc.data()?.name || "",
        action: "bulk_update",
        previousStock: previousStock,
        newStock: update.newStock,
        change: update.newStock - previousStock,
        reason: update.reason || "Bulk stock update",
        performedBy: context.auth.uid,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });

      results.success.push(update.productId);
    } catch (error) {
      results.failed.push(`${update.productId}: ${error}`);
    }
  }

  await batch.commit();

  return {
    success: true,
    updated: results.success.length,
    failed: results.failed.length,
    errors: results.failed,
  };
});

/**
 * Import stock from CSV data
 */
export const importStock = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in"
    );
  }

  const adminDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!adminDoc.exists || !adminDoc.data()?.admin) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Admin access required"
    );
  }

  const { items } = data as {
    items: Array<{ sku: string; stock: number }>;
  };

  if (!items || !Array.isArray(items)) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Items array is required"
    );
  }

  const results = {
    success: 0,
    failed: 0,
    errors: [] as string[],
  };

  for (const item of items) {
    try {
      // Find product by SKU
      const querySnapshot = await db
        .collection("products")
        .where("sku", "==", item.sku)
        .limit(1)
        .get();

      if (querySnapshot.empty) {
        results.errors.push(`SKU not found: ${item.sku}`);
        results.failed++;
        continue;
      }

      const productDoc = querySnapshot.docs[0];
      const previousStock = productDoc.data().stock || 0;

      // Update stock
      await productDoc.ref.update({
        stock: item.stock,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Log the change
      await db.collection("inventory_logs").add({
        productId: productDoc.id,
        productName: productDoc.data().name || "",
        action: "import",
        previousStock: previousStock,
        newStock: item.stock,
        change: item.stock - previousStock,
        reason: "CSV Import",
        performedBy: context.auth.uid,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });

      results.success++;
    } catch (error) {
      results.errors.push(`Error processing ${item.sku}: ${error}`);
      results.failed++;
    }
  }

  return results;
});

// =============================================================================
// ORDER NOTIFICATIONS
// =============================================================================

/**
 * Send notification when a new order is placed
 */
export const onNewOrder = functions.firestore
  .document("orders/{orderId}")
  .onCreate(async (snap, context) => {
    const order = snap.data();
    const orderId = context.params.orderId;

    // Get all admins to notify
    const adminsSnapshot = await db
      .collection("admins")
      .where("admin", "==", true)
      .get();

    const batch = db.batch();

    for (const adminDoc of adminsSnapshot.docs) {
      // Create notification for each admin
      const notificationRef = db.collection("notifications").doc();
      batch.set(notificationRef, {
        type: "new_order",
        title: "New Order Received",
        message: `Order #${orderId.substring(0, 8).toUpperCase()} - $${order.total.toFixed(2)}`,
        orderId: orderId,
        userId: adminDoc.id,
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    // Update inventory (reduce stock)
    const items = order.items || [];
    for (const item of items) {
      const productRef = db.collection("products").doc(item.productId);
      await productRef.update({
        stock: admin.firestore.FieldValue.increment(-item.quantity),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      // Log inventory change
      await db.collection("inventory_logs").add({
        productId: item.productId,
        productName: item.productName,
        action: "order_placed",
        change: -item.quantity,
        orderId: orderId,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    return null;
  });

/**
 * Restore inventory when an order is cancelled
 */
export const onOrderCancelled = functions.firestore
  .document("orders/{orderId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    const orderId = context.params.orderId;

    // Check if order was cancelled
    if (before.status !== "cancelled" && after.status === "cancelled") {
      const items = after.items || [];

      for (const item of items) {
        const productRef = db.collection("products").doc(item.productId);
        await productRef.update({
          stock: admin.firestore.FieldValue.increment(item.quantity),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Log inventory change
        await db.collection("inventory_logs").add({
          productId: item.productId,
          productName: item.productName,
          action: "order_cancelled",
          change: item.quantity,
          orderId: orderId,
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    }

    return null;
  });

// =============================================================================
// LOW STOCK ALERTS
// =============================================================================

/**
 * Check for low stock products daily
 */
export const checkLowStock = functions.pubsub
  .schedule("every day 09:00")
  .timeZone("America/New_York")
  .onRun(async () => {
    const LOW_STOCK_THRESHOLD = 5;

    // Get products with low stock
    const lowStockSnapshot = await db
      .collection("products")
      .where("stock", "<=", LOW_STOCK_THRESHOLD)
      .where("stock", ">", 0)
      .get();

    const outOfStockSnapshot = await db
      .collection("products")
      .where("stock", "<=", 0)
      .get();

    if (lowStockSnapshot.empty && outOfStockSnapshot.empty) {
      return null;
    }

    // Get all admins
    const adminsSnapshot = await db
      .collection("admins")
      .where("admin", "==", true)
      .get();

    const batch = db.batch();

    const lowStockProducts = lowStockSnapshot.docs.map(
      (doc) => doc.data().name
    );
    const outOfStockProducts = outOfStockSnapshot.docs.map(
      (doc) => doc.data().name
    );

    for (const adminDoc of adminsSnapshot.docs) {
      const notificationRef = db.collection("notifications").doc();
      batch.set(notificationRef, {
        type: "low_stock_alert",
        title: "Low Stock Alert",
        message: `${lowStockSnapshot.size} products low on stock, ${outOfStockSnapshot.size} out of stock`,
        lowStockProducts: lowStockProducts.slice(0, 5),
        outOfStockProducts: outOfStockProducts.slice(0, 5),
        userId: adminDoc.id,
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    return null;
  });

// =============================================================================
// ANALYTICS AGGREGATION
// =============================================================================

/**
 * Aggregate daily analytics
 */
export const aggregateDailyStats = functions.pubsub
  .schedule("every day 00:05")
  .timeZone("America/New_York")
  .onRun(async () => {
    const yesterday = new Date();
    yesterday.setDate(yesterday.getDate() - 1);
    yesterday.setHours(0, 0, 0, 0);

    const today = new Date(yesterday);
    today.setDate(today.getDate() + 1);

    const dateString = yesterday.toISOString().split("T")[0];

    // Get orders from yesterday
    const ordersSnapshot = await db
      .collection("orders")
      .where("createdAt", ">=", admin.firestore.Timestamp.fromDate(yesterday))
      .where("createdAt", "<", admin.firestore.Timestamp.fromDate(today))
      .get();

    let totalOrders = 0;
    let totalRevenue = 0;
    let totalItems = 0;
    const statusCounts: Record<string, number> = {};
    const categorySales: Record<string, number> = {};

    for (const orderDoc of ordersSnapshot.docs) {
      const order = orderDoc.data();
      totalOrders++;
      totalRevenue += order.total || 0;

      const status = order.status || "pending";
      statusCounts[status] = (statusCounts[status] || 0) + 1;

      for (const item of order.items || []) {
        totalItems += item.quantity || 0;
        const category = item.category || "Other";
        categorySales[category] =
          (categorySales[category] || 0) + (item.total || 0);
      }
    }

    // Get products count
    const productsSnapshot = await db.collection("products").count().get();
    const totalProducts = productsSnapshot.data().count;

    // Get low stock count
    const lowStockSnapshot = await db
      .collection("products")
      .where("stock", "<=", 5)
      .where("stock", ">", 0)
      .count()
      .get();
    const lowStockCount = lowStockSnapshot.data().count;

    // Get out of stock count
    const outOfStockSnapshot = await db
      .collection("products")
      .where("stock", "<=", 0)
      .count()
      .get();
    const outOfStockCount = outOfStockSnapshot.data().count;

    // Store daily stats
    await db.collection("daily_stats").doc(dateString).set({
      date: yesterday,
      totalOrders,
      totalRevenue,
      totalItems,
      averageOrderValue: totalOrders > 0 ? totalRevenue / totalOrders : 0,
      statusCounts,
      categorySales,
      totalProducts,
      lowStockCount,
      outOfStockCount,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return null;
  });

// =============================================================================
// EXPORT DATA
// =============================================================================

/**
 * Export products to CSV format
 */
export const exportProducts = functions.https.onCall(async (_data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in"
    );
  }

  const adminDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!adminDoc.exists || !adminDoc.data()?.admin) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Admin access required"
    );
  }

  const productsSnapshot = await db.collection("products").get();

  const products = productsSnapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      name: data.name || "",
      sku: data.sku || "",
      category: data.categoryName || "",
      basePrice: data.basePrice || 0,
      salePrice: data.salePrice || "",
      stock: data.stock || 0,
      isActive: data.isActive ? "Yes" : "No",
      isFeatured: data.isFeatured ? "Yes" : "No",
      createdAt: data.createdAt?.toDate().toISOString() || "",
    };
  });

  return { products };
});

/**
 * Export orders to CSV format
 */
export const exportOrders = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Must be logged in"
    );
  }

  const adminDoc = await db.collection("admins").doc(context.auth.uid).get();
  if (!adminDoc.exists || !adminDoc.data()?.admin) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Admin access required"
    );
  }

  const { startDate, endDate } = data || {};

  let query = db.collection("orders").orderBy("createdAt", "desc");

  if (startDate) {
    query = query.where(
      "createdAt",
      ">=",
      admin.firestore.Timestamp.fromDate(new Date(startDate))
    );
  }

  if (endDate) {
    query = query.where(
      "createdAt",
      "<=",
      admin.firestore.Timestamp.fromDate(new Date(endDate))
    );
  }

  const ordersSnapshot = await query.limit(10000).get();

  const orders = ordersSnapshot.docs.map((doc) => {
    const data = doc.data();
    return {
      id: doc.id,
      customerEmail: data.customerEmail || "",
      customerName: data.customerName || "",
      status: data.status || "",
      paymentStatus: data.paymentStatus || "",
      subtotal: data.subtotal || 0,
      discount: data.discount || 0,
      shipping: data.shipping || 0,
      tax: data.tax || 0,
      total: data.total || 0,
      itemsCount: (data.items || []).length,
      trackingNumber: data.trackingNumber || "",
      createdAt: data.createdAt?.toDate().toISOString() || "",
    };
  });

  return { orders };
});
