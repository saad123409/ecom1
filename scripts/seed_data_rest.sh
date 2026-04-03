#!/bin/bash
# Seed sample data to Firestore using Firebase REST API

PROJECT_ID="shopistr-519cd"
BASE_URL="https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents"

echo "Getting Firebase access token..."
TOKEN=$(gcloud auth print-access-token 2>/dev/null)

if [ -z "$TOKEN" ]; then
  echo "Failed to get token. Trying firebase login..."
  firebase login --no-localhost
  TOKEN=$(gcloud auth print-access-token 2>/dev/null)
fi

if [ -z "$TOKEN" ]; then
  echo "Unable to authenticate. Please run: gcloud auth login"
  exit 1
fi

echo "Creating sample data..."

# Function to create a Firestore document
create_doc() {
  local collection=$1
  local doc_id=$2
  local data=$3
  
  curl -s -X PATCH \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    "${BASE_URL}/${collection}/${doc_id}?updateMask.fieldPaths=*" \
    -d "$data" > /dev/null
  
  if [ $? -eq 0 ]; then
    echo "  ✓ Created ${collection}/${doc_id}"
  else
    echo "  ✗ Failed to create ${collection}/${doc_id}"
  fi
}

# Current timestamp
NOW=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

echo ""
echo "Creating categories..."

create_doc "categories" "electronics" '{
  "fields": {
    "name": {"stringValue": "Electronics"},
    "description": {"stringValue": "Phones, Laptops, Accessories"},
    "image": {"stringValue": "https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400"},
    "isActive": {"booleanValue": true},
    "order": {"integerValue": "1"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "categories" "clothing" '{
  "fields": {
    "name": {"stringValue": "Clothing"},
    "description": {"stringValue": "Men and Women Fashion"},
    "image": {"stringValue": "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400"},
    "isActive": {"booleanValue": true},
    "order": {"integerValue": "2"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "categories" "home" '{
  "fields": {
    "name": {"stringValue": "Home & Living"},
    "description": {"stringValue": "Furniture, Decor, Kitchen"},
    "image": {"stringValue": "https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400"},
    "isActive": {"booleanValue": true},
    "order": {"integerValue": "3"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "categories" "beauty" '{
  "fields": {
    "name": {"stringValue": "Beauty & Health"},
    "description": {"stringValue": "Skincare, Makeup, Wellness"},
    "image": {"stringValue": "https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400"},
    "isActive": {"booleanValue": true},
    "order": {"integerValue": "4"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

echo ""
echo "Creating products..."

create_doc "products" "prod_iphone15" '{
  "fields": {
    "name": {"stringValue": "iPhone 15 Pro"},
    "description": {"stringValue": "Latest Apple smartphone with A17 Pro chip, titanium design, and advanced camera system."},
    "categoryId": {"stringValue": "electronics"},
    "categoryName": {"stringValue": "Electronics"},
    "basePrice": {"doubleValue": 129900},
    "salePrice": {"doubleValue": 119900},
    "stock": {"integerValue": "25"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "IPHONE15PRO"},
    "weight": {"doubleValue": 0.187},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_samsung_s24" '{
  "fields": {
    "name": {"stringValue": "Samsung Galaxy S24 Ultra"},
    "description": {"stringValue": "Premium Android flagship with S Pen, 200MP camera."},
    "categoryId": {"stringValue": "electronics"},
    "categoryName": {"stringValue": "Electronics"},
    "basePrice": {"doubleValue": 134999},
    "stock": {"integerValue": "15"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "SAMS24ULTRA"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_macbook" '{
  "fields": {
    "name": {"stringValue": "MacBook Air M3"},
    "description": {"stringValue": "Ultra-thin laptop with M3 chip and Retina display."},
    "categoryId": {"stringValue": "electronics"},
    "categoryName": {"stringValue": "Electronics"},
    "basePrice": {"doubleValue": 114900},
    "stock": {"integerValue": "8"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": false},
    "sku": {"stringValue": "MBAIRM3"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_headphones" '{
  "fields": {
    "name": {"stringValue": "Sony WH-1000XM5"},
    "description": {"stringValue": "Industry-leading noise cancelling wireless headphones."},
    "categoryId": {"stringValue": "electronics"},
    "categoryName": {"stringValue": "Electronics"},
    "basePrice": {"doubleValue": 29990},
    "salePrice": {"doubleValue": 24990},
    "stock": {"integerValue": "5"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "SONYWH1000XM5"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_polo" '{
  "fields": {
    "name": {"stringValue": "Mens Classic Polo Shirt"},
    "description": {"stringValue": "Premium cotton polo shirt for casual occasions."},
    "categoryId": {"stringValue": "clothing"},
    "categoryName": {"stringValue": "Clothing"},
    "basePrice": {"doubleValue": 1499},
    "salePrice": {"doubleValue": 999},
    "stock": {"integerValue": "150"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1625910513413-5fc28c0d8c53?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": false},
    "sku": {"stringValue": "POLO-M-CLASSIC"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_dress" '{
  "fields": {
    "name": {"stringValue": "Womens Summer Dress"},
    "description": {"stringValue": "Floral print summer dress, lightweight and comfortable."},
    "categoryId": {"stringValue": "clothing"},
    "categoryName": {"stringValue": "Clothing"},
    "basePrice": {"doubleValue": 2499},
    "stock": {"integerValue": "75"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1572804013427-4d7ca7268217?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "DRESS-W-SUMMER"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_sofa" '{
  "fields": {
    "name": {"stringValue": "Premium Leather Sofa"},
    "description": {"stringValue": "3-seater genuine leather sofa with modern design."},
    "categoryId": {"stringValue": "home"},
    "categoryName": {"stringValue": "Home & Living"},
    "basePrice": {"doubleValue": 89999},
    "salePrice": {"doubleValue": 74999},
    "stock": {"integerValue": "3"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "SOFA-LEATHER-3S"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_dinner_set" '{
  "fields": {
    "name": {"stringValue": "Ceramic Dinner Set"},
    "description": {"stringValue": "24-piece ceramic dinner set with elegant design."},
    "categoryId": {"stringValue": "home"},
    "categoryName": {"stringValue": "Home & Living"},
    "basePrice": {"doubleValue": 4999},
    "stock": {"integerValue": "0"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1603199506016-5d54ebfc4e37?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": false},
    "sku": {"stringValue": "DINNER-CERAMIC-24"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_serum" '{
  "fields": {
    "name": {"stringValue": "Vitamin C Serum"},
    "description": {"stringValue": "Brightening vitamin C serum for glowing skin."},
    "categoryId": {"stringValue": "beauty"},
    "categoryName": {"stringValue": "Beauty & Health"},
    "basePrice": {"doubleValue": 1299},
    "salePrice": {"doubleValue": 999},
    "stock": {"integerValue": "200"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": true},
    "sku": {"stringValue": "SERUM-VITC"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "products" "prod_shampoo" '{
  "fields": {
    "name": {"stringValue": "Organic Shampoo"},
    "description": {"stringValue": "Sulfate-free organic shampoo for healthy hair."},
    "categoryId": {"stringValue": "beauty"},
    "categoryName": {"stringValue": "Beauty & Health"},
    "basePrice": {"doubleValue": 599},
    "stock": {"integerValue": "2"},
    "images": {"arrayValue": {"values": [{"stringValue": "https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d?w=400"}]}},
    "videos": {"arrayValue": {"values": []}},
    "attributes": {"mapValue": {"fields": {}}},
    "variants": {"arrayValue": {"values": []}},
    "isActive": {"booleanValue": true},
    "isFeatured": {"booleanValue": false},
    "sku": {"stringValue": "SHAMPOO-ORG"},
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

# Calculate timestamps for orders
ORDER1_TIME=$(date -u -v-2d +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u -d "2 days ago" +"%Y-%m-%dT%H:%M:%SZ")
ORDER2_TIME=$(date -u -v-1d +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u -d "1 day ago" +"%Y-%m-%dT%H:%M:%SZ")
ORDER3_TIME=$(date -u -v-3d +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u -d "3 days ago" +"%Y-%m-%dT%H:%M:%SZ")
ORDER4_TIME=$(date -u -v-7d +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -u -d "7 days ago" +"%Y-%m-%dT%H:%M:%SZ")

echo ""
echo "Creating orders..."

create_doc "orders" "order_001" '{
  "fields": {
    "status": {"stringValue": "delivered"},
    "paymentStatus": {"stringValue": "completed"},
    "total": {"doubleValue": 149890},
    "subtotal": {"doubleValue": 144890},
    "shippingCost": {"doubleValue": 5000},
    "shippingAddress": {
      "mapValue": {
        "fields": {
          "name": {"stringValue": "Rahul Kumar"},
          "phone": {"stringValue": "+91 9876543210"},
          "address": {"stringValue": "123 Main Street"},
          "city": {"stringValue": "Mumbai"},
          "state": {"stringValue": "Maharashtra"},
          "pincode": {"stringValue": "400001"}
        }
      }
    },
    "items": {
      "arrayValue": {
        "values": [
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_iphone15"},
                "name": {"stringValue": "iPhone 15 Pro"},
                "quantity": {"integerValue": "1"},
                "price": {"doubleValue": 119900}
              }
            }
          },
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_headphones"},
                "name": {"stringValue": "Sony WH-1000XM5"},
                "quantity": {"integerValue": "1"},
                "price": {"doubleValue": 24990}
              }
            }
          }
        ]
      }
    },
    "createdAt": {"timestampValue": "'$ORDER1_TIME'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "orders" "order_002" '{
  "fields": {
    "status": {"stringValue": "processing"},
    "paymentStatus": {"stringValue": "completed"},
    "total": {"doubleValue": 77498},
    "subtotal": {"doubleValue": 74998},
    "shippingCost": {"doubleValue": 2500},
    "shippingAddress": {
      "mapValue": {
        "fields": {
          "name": {"stringValue": "Priya Sharma"},
          "phone": {"stringValue": "+91 9876543211"},
          "address": {"stringValue": "456 Park Avenue"},
          "city": {"stringValue": "Delhi"},
          "state": {"stringValue": "Delhi"},
          "pincode": {"stringValue": "110001"}
        }
      }
    },
    "items": {
      "arrayValue": {
        "values": [
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_sofa"},
                "name": {"stringValue": "Premium Leather Sofa"},
                "quantity": {"integerValue": "1"},
                "price": {"doubleValue": 74999}
              }
            }
          }
        ]
      }
    },
    "createdAt": {"timestampValue": "'$ORDER2_TIME'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "orders" "order_003" '{
  "fields": {
    "status": {"stringValue": "pending"},
    "paymentStatus": {"stringValue": "pending"},
    "total": {"doubleValue": 3497},
    "subtotal": {"doubleValue": 2997},
    "shippingCost": {"doubleValue": 500},
    "shippingAddress": {
      "mapValue": {
        "fields": {
          "name": {"stringValue": "Amit Patel"},
          "phone": {"stringValue": "+91 9876543212"},
          "address": {"stringValue": "789 Garden View"},
          "city": {"stringValue": "Ahmedabad"},
          "state": {"stringValue": "Gujarat"},
          "pincode": {"stringValue": "380001"}
        }
      }
    },
    "items": {
      "arrayValue": {
        "values": [
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_polo"},
                "name": {"stringValue": "Mens Classic Polo Shirt"},
                "quantity": {"integerValue": "2"},
                "price": {"doubleValue": 999}
              }
            }
          }
        ]
      }
    },
    "createdAt": {"timestampValue": "'$NOW'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "orders" "order_004" '{
  "fields": {
    "status": {"stringValue": "shipped"},
    "paymentStatus": {"stringValue": "completed"},
    "total": {"doubleValue": 137499},
    "subtotal": {"doubleValue": 134999},
    "shippingCost": {"doubleValue": 2500},
    "shippingAddress": {
      "mapValue": {
        "fields": {
          "name": {"stringValue": "Sneha Reddy"},
          "phone": {"stringValue": "+91 9876543213"},
          "address": {"stringValue": "101 Tech Park"},
          "city": {"stringValue": "Bangalore"},
          "state": {"stringValue": "Karnataka"},
          "pincode": {"stringValue": "560001"}
        }
      }
    },
    "items": {
      "arrayValue": {
        "values": [
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_samsung_s24"},
                "name": {"stringValue": "Samsung Galaxy S24 Ultra"},
                "quantity": {"integerValue": "1"},
                "price": {"doubleValue": 134999}
              }
            }
          }
        ]
      }
    },
    "createdAt": {"timestampValue": "'$ORDER3_TIME'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

create_doc "orders" "order_005" '{
  "fields": {
    "status": {"stringValue": "delivered"},
    "paymentStatus": {"stringValue": "completed"},
    "total": {"doubleValue": 117400},
    "subtotal": {"doubleValue": 114900},
    "shippingCost": {"doubleValue": 2500},
    "shippingAddress": {
      "mapValue": {
        "fields": {
          "name": {"stringValue": "Vikram Singh"},
          "phone": {"stringValue": "+91 9876543214"},
          "address": {"stringValue": "202 Lake View"},
          "city": {"stringValue": "Chennai"},
          "state": {"stringValue": "Tamil Nadu"},
          "pincode": {"stringValue": "600001"}
        }
      }
    },
    "items": {
      "arrayValue": {
        "values": [
          {
            "mapValue": {
              "fields": {
                "productId": {"stringValue": "prod_macbook"},
                "name": {"stringValue": "MacBook Air M3"},
                "quantity": {"integerValue": "1"},
                "price": {"doubleValue": 114900}
              }
            }
          }
        ]
      }
    },
    "createdAt": {"timestampValue": "'$ORDER4_TIME'"},
    "updatedAt": {"timestampValue": "'$NOW'"}
  }
}'

echo ""
echo "Creating banner..."

create_doc "banners" "banner_summer_sale" '{
  "fields": {
    "title": {"stringValue": "Summer Sale"},
    "subtitle": {"stringValue": "Up to 50% off on Electronics"},
    "image": {"stringValue": "https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=800"},
    "link": {"stringValue": "/products?category=electronics"},
    "isActive": {"booleanValue": true},
    "priority": {"integerValue": "1"},
    "createdAt": {"timestampValue": "'$NOW'"}
  }
}'

echo ""
echo "✅ Sample data creation completed!"
echo ""
echo "Refresh the admin dashboard to see the data."
