# Product Catalog

แอปพลิเคชัน Flutter สำหรับร้านค้าออนไลน์ ดึงข้อมูลสินค้าจริงจาก [DummyJSON API](https://dummyjson.com/docs) — ค้นหา เรียงลำดับ ดูรายละเอียด เพิ่มลงตะกร้า สั่งซื้อ และเข้าสู่ระบบด้วยบัญชีจริง รองรับทั้ง Android และ iOS

## ฟีเจอร์

หน้าจอหลักแบ่งเป็น 4 แท็บด้านล่าง (Home / Chat / Cart / Profile):

### 🏠 หน้าแรก (Home)
- **Product List** — แสดงสินค้าแบบ Grid พร้อม Infinite Scroll Pagination
- **Search** — ค้นหาสินค้าแบบ debounce (ไม่ยิง API ทุกตัวอักษรที่พิมพ์)
- **Category Filter** — กรองสินค้าตามหมวดหมู่ (จาก `/products/categories`) แบบชิปเลื่อนแนวนอน
- **Sort** — เรียงตามราคา (ต่ำ→สูง / สูง→ต่ำ) หรือคะแนนรีวิว ผ่านปุ่ม filter ข้างช่องค้นหา
- **Promo Banner** — ดึงสินค้าที่ส่วนลดสูงสุดจากรายการที่โหลดมาแสดงเป็นดีลเด่น
- **Pull to Refresh**, **Loading / Error / Empty State** ครบทุกหน้าจอ พร้อมปุ่มลองใหม่เมื่อเกิดข้อผิดพลาด
- **Product Detail** — เลื่อนดูรูปภาพได้หลายรูป, ลากลงเพื่อดูรูปแบบเต็ม (SliverAppBar stretch), แตะรูปเพื่อเปิดดูแบบเต็มจอพร้อม pinch-to-zoom/pan, ราคา/ส่วนลด, สต็อก, แท็ก, ข้อมูลการรับประกัน/จัดส่ง/คืนสินค้า, รีวิวจากลูกค้า

### 💬 แชท (Chat)
จำลองแชทกับ "ผู้ช่วยร้านค้า" ทำงานในเครื่องทั้งหมด (ไม่มี backend แชทจริง) — ตอบกลับแบบ keyword-matching (ราคา/จัดส่ง/คืนสินค้า/ทักทาย) พร้อม typing indicator

### 🛒 ตะกร้า (Cart)
- เพิ่มสินค้าลงตะกร้าจากหน้ารายละเอียด พร้อมเลือกจำนวน
- ปรับจำนวน / ปัดซ้ายเพื่อลบสินค้า (swipe to delete)
- สรุปยอด: ยอดรวมสินค้า, ส่วนลดรวม (คำนวณจริงจากส่วนลดต่อชิ้น), ค่าจัดส่ง, ยอดชำระ
- ปุ่ม "สั่งซื้อ" แสดง dialog ยืนยันแบบดีโม (ไม่เชื่อมระบบชำระเงินจริง)
- Badge นับจำนวนสินค้าบน bottom navigation

### 👤 โปรไฟล์ (Profile)
เข้าสู่ระบบจริงผ่าน `POST /auth/login` ของ DummyJSON (บัญชีทดสอบ `emilys` / `emilyspass`) แสดงข้อมูลผู้ใช้จริงจาก API พร้อมออกจากระบบ

## สถาปัตยกรรม

โปรเจกต์แบ่งเป็น 3 เลเยอร์ต่อฟีเจอร์ (แนว Clean Architecture แบบกระชับ ไม่มีการสร้าง abstraction เกินความจำเป็น — ฟีเจอร์ที่ไม่มี backend จริงอย่าง Cart/Chat จะไม่มี data/domain layer เพราะไม่จำเป็น):

```
lib/
├── core/                       สิ่งที่ใช้ร่วมกันทั้งแอป
│   ├── di/                     Dependency Injection (get_it)
│   ├── error/                  Custom exception + แปล error ให้อ่านง่าย
│   └── network/                Dio client และ endpoint constants
│
├── data/
│   ├── datasources/            เรียก API ด้วย Dio (product, auth)
│   ├── models/                 Model + JSON parsing (fromJson)
│   │   ├── product_model.dart, review_model.dart, category_model.dart, products_response_model.dart
│   │   ├── user_model.dart     ผลลัพธ์จาก DummyJSON auth
│   │   ├── cart_item.dart      โมเดลในตะกร้า (ไม่มี backend, อยู่ในเครื่องเท่านั้น)
│   │   └── chat_message.dart   ข้อความแชท (ไม่มี backend, อยู่ในเครื่องเท่านั้น)
│   └── repositories/           Implementation ของ repository (product, auth)
│
├── domain/
│   └── repositories/           Repository interface — abstraction สำหรับ mock/unit test
│       (product_repository.dart, auth_repository.dart)
│
├── presentation/
│   ├── bloc/                   State management (flutter_bloc)
│   │   ├── product/            ProductBloc — list, search, filter, sort, pagination
│   │   ├── product_detail/     ProductDetailCubit — โหลดสินค้ารายชิ้น
│   │   ├── auth/                AuthCubit — login/logout
│   │   ├── cart/                CartCubit — จัดการตะกร้าทั้งหมด
│   │   └── chat/                ChatCubit — ข้อความ + canned-reply logic
│   ├── pages/                  หน้าจอหลัก (List, Detail, Cart, Chat, Profile, Shell)
│   └── widgets/                 Widget ย่อยที่ใช้ซ้ำ (Card, Search field, Promo banner,
│                                 Fullscreen image viewer, State views, ...)
│
├── app.dart                     MaterialApp + Theme + root BlocProvider (Cart/Auth)
└── main.dart                    Entry point
```

**แนวคิดหลัก**

- Repository interface (`ProductRepository`, `AuthRepository`) เป็น abstraction ที่ Bloc/Cubit เห็น — mock แล้วเขียน unit test ได้โดยไม่ต้องยิง network จริง
- ใช้ Model เดียวกันทั้งใน data และ presentation layer (ไม่สร้าง entity ซ้ำซ้อน) เพราะ API คืนข้อมูลตรงกับที่ UI ต้องใช้อยู่แล้ว
- `ProductBloc` ใช้ `bloc_concurrency` (`droppable`/`restartable`) และ debounce การค้นหาด้วย `stream_transform` เพื่อป้องกัน race condition ระหว่าง event ที่ยิงถี่ๆ (เช่น scroll โหลดเพิ่มซ้ำ หรือพิมพ์ค้นหาเร็วๆ)
- `CartCubit` และ `AuthCubit` provide ไว้ที่ root ของแอป (`app.dart`) เพื่อให้เข้าถึงได้จากทุกหน้า รวมถึงหน้าที่ push ผ่าน `Navigator` เช่นหน้ารายละเอียดสินค้า
- `ChatCubit` ผูกกับหน้าแชทโดยตรง (ไม่ต้อง global เพราะ bottom nav ใช้ `IndexedStack` ที่ไม่ dispose หน้าที่ไม่ได้แสดงอยู่ — บทสนทนายังอยู่เมื่อสลับแท็บ)

## เทคโนโลยีที่ใช้

| ส่วน | Package |
|---|---|
| State Management | `flutter_bloc`, `bloc_concurrency`, `equatable` |
| Networking | `dio` |
| Dependency Injection | `get_it` |
| รูปภาพ | `cached_network_image` |
| Debounce search | `stream_transform` |
| Testing | `bloc_test`, `mocktail`, `flutter_test` |

## API ที่ใช้ (DummyJSON)

Base URL: `https://dummyjson.com`

| Endpoint | ใช้ทำอะไร |
|---|---|
| `GET /products?limit=&skip=` | รายการสินค้า + pagination |
| `GET /products/{id}` | รายละเอียดสินค้า |
| `GET /products/search?q=` | ค้นหาสินค้า |
| `GET /products/categories` | รายการหมวดหมู่ |
| `GET /products/category/{category}` | สินค้าตามหมวดหมู่ |
| `POST /auth/login` | เข้าสู่ระบบ (ใช้จริงในหน้าโปรไฟล์) |

ตะกร้าสินค้าและแชทเป็น state ในเครื่องล้วนๆ — DummyJSON ไม่มี backend ที่รองรับ cart/chat จริงแบบ persist ต่อผู้ใช้

## เริ่มต้นใช้งาน

```bash
flutter pub get
flutter run
```

รันทดสอบทั้งหมด:

```bash
flutter test
```

ตรวจโค้ดแบบ static analysis:

```bash
flutter analyze
```

## Testing

- **Unit test**
  - `test/data/models/product_model_test.dart` — ตรวจการ parse JSON เป็น Model (รวมกรณี field หาย/ค่า default)
  - `test/presentation/bloc/product_bloc_test.dart` — state transitions ของ `ProductBloc` (loading/success/failure, search, category, sort, pagination)
  - `test/presentation/bloc/cart_cubit_test.dart` — เพิ่ม/ลบ/ปรับจำนวนสินค้า, คำนวณยอดรวมและส่วนลด
  - `test/presentation/bloc/chat_cubit_test.dart` — canned-reply logic ตาม keyword และ flow ส่งข้อความ
  - `test/presentation/bloc/auth_cubit_test.dart` — login สำเร็จ/ล้มเหลว, logout
- **Widget test**
  - `test/presentation/widgets/product_card_test.dart` — การแสดงผลของการ์ดสินค้า (ราคา, ส่วนลด, สถานะสินค้าหมด)
  - `test/presentation/pages/product_list_page_test.dart` — หน้ารายการสินค้าทั้ง loading/success/error/empty state แบบ end-to-end โดย inject mock repository ผ่าน `get_it`
  - `test/widget_test.dart` — smoke test ว่าแอปสตาร์ทและแสดงหน้าแรกได้

ทุก Bloc/Cubit ทดสอบผ่าน mock repository ด้วย `mocktail` — ไม่มีการยิง network จริงระหว่างรันเทสต์

## โครงสร้างโฟลเดอร์เต็ม

ดูรายละเอียดโค้ดจริงได้ที่ [`lib/`](lib/) — จัดกลุ่มตามเลเยอร์ (`core`, `data`, `domain`, `presentation`) ตามที่อธิบายไว้ในหัวข้อสถาปัตยกรรมด้านบน
