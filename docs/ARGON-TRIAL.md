# ลอง Argon (Roadmap ขั้นที่ 1)

เป้าหมาย: ดูว่า Argon ใช้เป็นตัว sync ของ [DESIGN.md](DESIGN.md) ได้ไหม — ผ่านครบ 5 ข้อด้านล่าง

> ⚠️ **ห้ามลองกับ place เกมจริง (เช่น RPGSTUDIO)** ใช้ place ทดสอบใหม่เท่านั้น
> ตอนเชื่อมครั้งแรก Argon อาจเขียนทับ script ใน place ด้วยของจากไฟล์

## 0. ติดตั้ง (ครั้งเดียว)

```powershell
rokit add argon-rbx/argon --global
```

Rokit จะถามว่า trust tool นี้ไหม → ตอบ yes
CLI จะติดตั้ง Studio plugin ให้อัตโนมัติ (ถ้าไม่ขึ้นให้รัน `argon plugin install` แล้วเปิด Studio ใหม่)
VS Code extension `dervex.argon` ติดตั้งไว้แล้ว

## 1. เตรียม place ทดสอบ

1. Studio → New → Baseplate
2. File → Publish to Roblox → ตั้งชื่อ `ArgonTrial`
3. Home → Collaborate (Team Create) → เปิด แล้วเชิญเพื่อน 1 คน

## 2. เตรียมโปรเจกต์

```powershell
cd C:\Users\tongp\Desktop\RobloxGit
argon init trial --git
cd trial
argon serve
```

template เริ่มต้นไม่มี StarterGui — ต้องเพิ่ม `"StarterGui": { "$path": "src/Gui" }` ใน `default.project.json` และสร้างโฟลเดอร์ `src/Gui` ไม่งั้นข้อ 2 (UI) จะไม่ sync กลับ

## 3. เชื่อม Studio

1. ใน place `ArgonTrial` เปิด Argon plugin
2. กดรูปเฟือง (Settings):
   - **Two-Way Sync** → เปิด
   - **Syncback Properties** → เปิด (ต้องใช้สำหรับ UI)
   - **Only Code Mode** → ปิด (เพื่อให้ UI ที่ไม่มี script ถูก sync กลับด้วย)
3. กด Connect (localhost:8000)

## 4. ทดสอบ

| # | ทดสอบ | วิธี | ผ่าน? | หมายเหตุ |
|---|---|---|---|---|
| 1 | แก้ script ใน Studio → ไฟล์เปลี่ยน | สร้าง Script ใน ServerScriptService ใน Studio แก้โค้ด → ดูว่าไฟล์ `.luau` โผล่ใน `trial/src` | ✅ | script ใหม่ → `TrialTest.server.luau`; แก้ `Main` → diff ถูกต้อง; ทิศกลับ (แก้ไฟล์ → Studio) ก็ทำงาน |
| 2 | แก้ UI ใน Studio → ได้ไฟล์ commit ได้ | สร้าง ScreenGui + Frame + TextLabel ใน StarterGui → ดูไฟล์ที่ได้ แล้ว `git add . ; git commit -m test` → เปิด diff อ่านออกไหม | ✅ | ได้ `init.meta.json` ต่อ instance เก็บแค่ property ที่ไม่ใช่ค่า default อ่านง่าย แก้ `Text` แล้ว diff ออกบรรทัดเดียว |
| 3 | เพื่อน setup ใน 15 นาที | ให้เพื่อนทำข้อ 0–3 บนเครื่องตัวเอง จับเวลา | | |
| 4 | เพื่อน pull แล้วของเดิมไม่หาย | push repo ขึ้น GitHub → เพื่อน clone + serve + connect → script/UI ใน place ยังอยู่ครบไหม | | |
| 5 | 2 คนเปิด Argon เข้า Team Create พร้อมกัน | ทั้งสองคน connect พร้อมกัน → แต่ละคนแก้ script **คนละตัว** → แล้วลองแก้ script **ตัวเดียวกัน** → ใครทับใคร? ไฟล์ของแต่ละเครื่องตรงกันไหม? | | |

ข้อ 5 สำคัญที่สุด — การออกแบบทั้งหมดขึ้นกับข้อนี้

## ข้อสังเกตจากการทดสอบ (2026-12-17, Argon 2.0.29, place ไม่ได้ publish คนเดียว)

- ตอน connect ครั้งแรก Argon เขียนไฟล์ template ใหม่ทำให้ line ending เปลี่ยน (LF/CRLF) → git เห็นว่า `Hello.luau` ถูกแก้ทั้งที่เนื้อหาเหมือนเดิม ควรใส่ `.gitattributes` (`* text=auto eol=lf`) ใน repo จริง
- ข้อ 1–2 ทดสอบด้วยการแก้ผ่าน Luau (ChangeHistoryService) ไม่ใช่การพิมพ์ใน Script Editor ตรง ๆ — ควรลองพิมพ์เองอีกครั้งให้ชัวร์
- ข้อ 3–5 ยังไม่ได้ทดสอบ (ต้องมีเพื่อน + GitHub repo + Team Create)

## ผลที่ได้

เขียนผลในตารางด้านบน แล้วส่งกลับมาคุยต่อ:
- ผ่านหมด → เริ่ม v0.1
- ไม่ผ่านข้อไหน → ข้อนั้นคือสิ่งที่เครื่องมือของเราต้องแก้ หรือต้องหาตัว sync อื่น
