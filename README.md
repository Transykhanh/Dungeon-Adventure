# Dungeon Adventure

Trò chơi hành động khám phá hầm ngục góc nhìn từ trên xuống, phát triển bằng **Godot 4.7**. Người chơi chiến đấu với quái, dùng kỹ năng, mở rương, thu thập Coin/Gem và đối đầu boss.

## Yêu cầu

- Godot **4.7 trở lên** (bản Standard).
- Git để clone/cập nhật mã nguồn.
- Không cần cài thêm plugin hoặc thư viện ngoài.

## Clone, cập nhật và chạy

Clone repository từ GitHub (thay URL bằng địa chỉ repository của bạn):

```bash
git clone https://github.com/<username>/<repository>.git
cd <repository>
```

Mở thư mục vừa clone trong Godot Project Manager bằng **Import**, chọn file `project.godot`, sau đó nhấn **Import & Edit**. Nhấn **F5** để chạy game từ màn hình chính. Trong editor, **F6** chạy scene đang mở.

Có thể cập nhật mã nguồn sau này bằng:

```bash
git pull
```

Nếu dùng terminal và đã thêm Godot vào `PATH`, chạy từ thư mục dự án:

```bash
godot --path .
```

Godot sẽ tự tạo lại thư mục cache `.godot/` và import asset khi mở dự án lần đầu.

## Điều khiển

| Phím | Chức năng |
| --- | --- |
| `WASD` hoặc phím mũi tên | Di chuyển |
| `Shift` | Chạy nhanh |
| `Space` | Nhảy |
| `J` hoặc chuột trái | Đánh thường |
| `1`–`4` | Dùng kỹ năng |
| `E` | Mở rương hoặc dùng cổng khi đứng gần |
| `Esc` | Mở/đóng menu tạm dừng |

## Nội dung hiện có

- Nhân vật có thanh máu, Coin/Gem, kỹ năng và thời gian hồi chiêu.
- Quái thường gồm Goblin, Ghost, Skeleton, Slime, Snake và Flying Skull; có AI đuổi theo/tấn công và thanh máu trên đầu.
- Có thùng tương tác, vụ nổ, rương báu, vật phẩm rơi và bẫy.
- **Level 1** có Golem; sau khi hạ boss, cổng dịch chuyển xuất hiện.
- **Level 2** có Demon boss; hạ boss sẽ mở màn hình Victory.
- Nhạc nền và nhạc riêng khi giao chiến với boss.

Màn hình chính hiện mở Level 2 khi chọn **Play**. Có thể mở `world.tscn` trong Godot để chạy trực tiếp Level 1.

## Cấu trúc chính

- `Player/`: điều khiển, di chuyển và chiến đấu của người chơi.
- `Enemies/`, `Goblin/`, `Ghost/`, `Skeleton/`, `Slime/`, `quai/`: quái và hành vi.
- `Golem/`, `DemonBoss/`: boss và tài nguyên riêng.
- `Items/`: rương, cổng, Coin, Gem, thùng, bẫy và hiệu ứng.
- `HUD/`: giao diện trong game và hiệu ứng sát thương.
- `skill/`: hiệu ứng và scene kỹ năng.
- `world.tscn`, `Level2.tscn`: các màn chơi.
- `main.tscn`: menu chính.
- `GameOver/`, `Victory.tscn`: màn hình kết thúc lượt chơi.

## Git

Các file nguồn, scene, texture, âm thanh và file `.import` của Godot cần được giữ trong repository. Cache editor/import trong `.godot/`, file build/export cục bộ, file tạm và thiết lập IDE/máy cá nhân được bỏ qua trong `.gitignore`.
