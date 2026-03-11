# Flutter Thai ID Card Reader (Android + USB Smart Card)

โปรเจกต์นี้เป็นตัวอย่าง **Flutter app** สำหรับอ่านข้อมูลบัตรประชาชนไทยผ่านเครื่องอ่านบัตรแบบ USB โดยใช้แนวทาง Platform Channel ไปที่ Android native (Kotlin) และส่งข้อมูลกลับมาที่ Flutter UI

## รองรับเครื่องอ่านบัตร "ได้ทุกเครื่อง" ไหม?
ในทางปฏิบัติ การรองรับทุกยี่ห้อ 100% ทำไม่ได้ด้วยโค้ดชุดเดียว เพราะแต่ละเครื่องอ่านมี USB stack/driver behavior ต่างกัน

สิ่งที่โค้ดชุดนี้ทำแล้ว:
- ออกแบบให้ **ไม่ล็อกแค่รุ่นเดียว** (ไม่ fix product id ตัวเดียว)
- แยกชั้น Flutter ↔ Native ทำให้เพิ่ม driver ใหม่ได้
- ใช้ APDU มาตรฐานบัตรประชาชนไทยในการอ่านข้อมูล

สิ่งที่ต้องทำเพิ่มเพื่อให้ครอบคลุมมากขึ้น:
- เพิ่มรายชื่อ vendor/product id ใน `device_filter.xml`
- เพิ่ม implementation สำหรับ reader ที่ไม่ compatible กับ ACS SDK
- ทดสอบจริงกับ reader แต่ละยี่ห้อ

## โครงสร้างไฟล์สำคัญ
- `lib/main.dart` หน้า UI สำหรับค้นหา reader และอ่านบัตร
- `lib/src/services/thai_id_card_reader_service.dart` ช่องทางเรียก native ด้วย MethodChannel
- `android/app/src/main/kotlin/com/example/flutter_reader/MainActivity.kt` โค้ด native อ่าน APDU จริง

## วิธีใช้งาน
1. ติดตั้ง Flutter SDK
2. ในโฟลเดอร์ `flutter_reader` รัน
   ```bash
   flutter pub get
   flutter run
   ```
3. เสียบเครื่องอ่านบัตร + ใส่บัตรประชาชน
4. กดปุ่ม `ค้นหาเครื่องอ่านบัตร` และ `อ่านบัตรประชาชน`

## ความปลอดภัยข้อมูล
ข้อมูลบัตรเป็นข้อมูลส่วนบุคคลสำคัญ ควร:
- ไม่ log ข้อมูลบัตรลง production log
- เข้ารหัสเมื่อส่งผ่าน network
- ขอ consent ผู้ใช้ก่อนอ่าน/บันทึกข้อมูล
