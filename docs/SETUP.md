# Setup — คำสั่งเดียว ติดตั้งพร้อม sync

ใช้ได้กับ Windows (PowerShell) ไม่ต้องติดตั้งอะไรก่อน

## ครั้งแรก

เปิด PowerShell แล้ววางคำสั่งเดียวนี้ (เปลี่ยน `<url โปรเจกต์เกม>`):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Punt-Deltatech/RobloxGit/main/setup.ps1).TrimStart([char]0xFEFF))) -Repo <url โปรเจกต์เกม>
```

ถ้ามีไฟล์ `setup.ps1` ในเครื่องแล้ว:

```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1 -Repo <url โปรเจกต์เกม>
```

สคริปต์จะ:
1. ติดตั้ง Git (ผ่าน winget) ถ้ายังไม่มี
2. ติดตั้ง Rokit ถ้ายังไม่มี
3. ติดตั้ง Argon CLI
4. ติดตั้ง Argon plugin ลง Roblox Studio
5. ติดตั้ง VS Code extension (ถ้ามี VS Code)
6. clone โปรเจกต์ + สร้าง `.gitattributes`
7. pull โค้ดล่าสุด แล้วเริ่ม `argon serve` ที่ `localhost:8000`

จากนั้นใน Studio (ครั้งเดียว): Argon plugin → เฟือง → **Two-Way Sync** เปิด, **Syncback Properties** เปิด, **Only Code Mode** ปิด → **Connect**

## ครั้งต่อไป

รันคำสั่งเดิมซ้ำได้เลย อะไรที่ติดตั้งแล้วจะข้าม จะ pull ล่าสุดแล้วเริ่ม sync
หรือในโฟลเดอร์โปรเจกต์: `powershell -ExecutionPolicy Bypass -File <path>\setup.ps1`

## ตัวเลือก

| ตัวเลือก | ใช้เมื่อ |
|---|---|
| `-Path <โฟลเดอร์>` | โปรเจกต์อยู่ในเครื่องแล้ว |
| `-NoServe` | ติดตั้งอย่างเดียว ไม่เริ่ม sync |
| `-SkipPlugin` | ติดตั้ง Argon plugin จาก Creator Store แล้ว (กัน plugin ซ้ำ 2 ตัว) |
| `-Port <เลข>` | port 8000 ถูกใช้อยู่ |

## หมายเหตุ

- ถ้ามีไฟล์ที่ยังไม่ commit สคริปต์จะไม่ pull (กันงานหาย)
- ห้ามกด Connect กับ place เกมจริงจนกว่าจะแน่ใจว่าไฟล์ในโปรเจกต์ตรงกับของใน place
- ค่าใน Argon plugin (Two-Way Sync ฯลฯ) ตั้งจากสคริปต์ไม่ได้ ต้องตั้งใน Studio เอง
