# RobloxGit — Design

ตัวกลางที่ทำให้ทีม Roblox ทำงานหลายคนใน workspace เดียว sync สองทาง ใช้สะดวก เข้าใจง่าย ติดตั้งง่าย

## ปัญหา

- Rojo sync ได้ทางเดียว (ไฟล์ → Studio) แก้ใน Studio แล้วไม่กลับมาที่ไฟล์
- แก้ part / model / UI ใน Studio แล้วเอาเข้า git ไม่ได้
- ทำงานหลายคนต้อง setup เยอะ

## แนวทางหลัก

**Team Create place เดียวเป็นต้นฉบับ** มี **เครื่องหลัก (host)** หนึ่งเครื่องเป็นสะพานลง git
ใช้ **Argon** เป็นตัว sync ส่วนเครื่องมือของเราเป็นชั้นความสะดวกที่ครอบไว้ (ไม่เขียน sync engine เอง)

```
VS Code (A) ─ Argon ─ Studio A ┐
VS Code (B) ─ Argon ─ Studio B ├─ Team Create place (ต้นฉบับ)
Builder     ───────── Studio C ┘          │
                                เครื่องหลัก ─ ไฟล์ ─ git ─ GitHub (private)
```

## อะไรเข้า git

| เข้า git | ไม่เข้า git (อยู่ใน Team Create / Packages) |
|---|---|
| Script (.luau) | Map, terrain |
| UI (ScreenGui) | Mesh, model ใหญ่ |
| Instance เชิงโครงสร้าง (config, RemoteEvent, data module) | |
| เอกสารใน `docs/` (Markdown) | |

## บทบาทในทีม

- **คนเขียนโค้ด** — แก้ใน VS Code → Argon sync เข้า Studio ของตัวเอง → Team Create กระจายให้ทุกคน ไม่ต้องใช้ git; ไฟล์ในเครื่องเป็นแค่ที่แก้โค้ด
- **Builder** — แก้ใน Studio ตามปกติ
- **เครื่องหลัก** — เครื่องเดียวที่ใช้ git

## เครื่องหลัก

- Commit อัตโนมัติทุก 10 นาทีเมื่อมีการเปลี่ยนแปลง (กันงานหาย)
- ปุ่ม **Save version** ใน plugin + ข้อความ สำหรับ milestone
- ข้อความ commit บอกคนแก้จากข้อมูลการจอง เช่น `Updated Combat.luau (by A)`; แก้โดยไม่ได้จอง → `(by Team Create)`
- เครื่องหลักปิด → Team Create ใช้ได้ปกติ แค่ไม่ commit; เปิดใหม่ → commit ของที่ค้างทันที
- ไม่ย้าย host อัตโนมัติ แต่คนอื่นกดปุ่มเดียวเพื่อเป็นเครื่องหลักแทนได้

## ระบบจอง (lock)

- เก็บเป็น attribute `LockedBy` บน script ใน place เอง → Team Create sync ให้ทุกคนเห็น ไม่ต้องมี server แยก
- Plugin แสดงไอคอนกุญแจ + ชื่อคนที่กำลังแก้
- ปลดอัตโนมัติเมื่อคนนั้นออกจาก Team Create หรือไม่ได้แก้นานเกิน 30 นาที
- (ภายหลัง) ปุ่ม "ขอแก้" ส่งคำขอไปหาคนที่จองอยู่

## เมื่อแก้ชนกัน

หยุด sync แล้วแสดงทั้งสองเวอร์ชันให้คนเลือก — เครื่องมือไม่ตัดสินใจแทนคน

## Restore (git → Team Create)

- ปุ่ม **Restore** ใน plugin: เลือก commit → เครื่องหลักเขียนเวอร์ชันนั้นกลับเข้า Team Create
- ย้อนได้ทีละ script หรือทั้งโปรเจกต์
- ห้ามย้อน script ที่มีคนจองอยู่
- ไม่รองรับการแก้ไฟล์บน GitHub โดยตรงแล้วดึงกลับ (ต้นฉบับมีที่เดียว)

## หน้าจอ

Studio plugin (ทุกคนเปิด Studio อยู่แล้ว) + โปรแกรมเล็ก ๆ รันเบื้องหลัง (plugin สั่ง git เองไม่ได้)

## ติดตั้ง

- เริ่มจาก `docs/SETUP.md` ทีละขั้น เป้าหมาย setup เสร็จใน 15 นาที
- ตัวติดตั้งคลิกเดียว (git + Argon + plugin) ทำทีหลัง
- รองรับ Windows

## Workspace

- v0.1 รองรับ place เดียว
- จัดโครง repo ให้ขยายได้ภายหลัง:
  - หลาย place → `places/<name>/`
  - โค้ดใช้ร่วมข้าม place → `shared/`

## Repo

GitHub private; ช่วงแรก push เข้า `main` ตรง (มีแค่เครื่องหลักที่ push) ถ้าชนบ่อยค่อยใช้ branch

## Roadmap

1. **ลอง Argon** — ต้องผ่านทุกข้อ:
   - [ ] แก้ script ใน Studio แล้วไฟล์ในเครื่องเปลี่ยนตาม
   - [ ] แก้ UI ใน Studio แล้วได้ไฟล์ที่ commit ได้
   - [ ] เพื่อน setup เสร็จภายใน 15 นาที
   - [ ] เพื่อน pull แล้ว sync เข้า Studio โดยของเดิมไม่หาย
   - [ ] 2 คนเปิด Argon เข้า Team Create เดียวกันพร้อมกันได้

   ไม่ผ่าน → กลับมาตัดสินใจใหม่ว่าใช้อะไรเป็นตัว sync
2. **v0.1** — commit อัตโนมัติ + ปุ่ม Save version + `docs/SETUP.md`
3. **v0.2** — ระบบจอง + ไอคอนกุญแจ
4. **v0.3** — ปุ่ม Restore
