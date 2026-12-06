# Dungeon Adventure

Game hành động dungeon góc nhìn từ trên xuống, xây dựng bằng Godot 4.7. Người chơi khám phá hầm ngục, chiến đấu với quái, mở rương và tìm cổng sau khi đánh bại boss.

## Chạy game

1. Mở `project.godot` bằng Godot 4.7 trở lên.
2. Nhấn **F6** để chạy màn hình chính hoặc **F5** để chạy project.

## Điều khiển

| Phím | Chức năng |
| --- | --- |
| `WASD` hoặc phím mũi tên | Di chuyển |
| `Shift` | Chạy nhanh |
| `Space` | Nhảy |
| `J` hoặc chuột trái | Đánh thường |
| `1` – `4` | Dùng skill; các ô HUD hiển thị thời gian hồi chiêu |
| `E` | Mở rương khi đứng gần |
| `Esc` | Mở/đóng menu tạm dừng |

## Tính năng

- Nhân vật có 10 HP. Cứ 5 đòn quái đánh trúng, nhân vật mất 1 HP.
- Coin và Gem có bộ đếm riêng trên HUD. Đi qua vật phẩm để nhặt.
- Quái có 35% tỉ lệ rơi vật phẩm; rương gỗ có 85% tỉ lệ rơi. Vật phẩm rơi được chọn giữa Coin và Gem.
- Rương lớn chứa 10 Coin và 5 Gem.
- Khi boss bị hạ, một cổng xuất hiện giữa phòng boss.
- Khi nhân vật hết máu, màn hình Game Over hiển thị số Coin/Gem của lượt chơi, có thể chơi lại, về menu hoặc thoát game.

## Cấu trúc thư mục

- `Player/`: nhân vật, điều khiển, chiến đấu và nhặt vật phẩm.
- `Enemies/`, `Slime/`, `Goblin/`, `Skeleton/`, `Ghost/`, `Golem/`: AI và hành vi quái.
- `Items/`: Coin, Gem, thùng gỗ, rương và Portal.
- `HUD/`: giao diện trong game, thanh máu, số vật phẩm, cooldown skill và hiệu ứng sát thương.
- `GameOver/`: màn hình Game Over.
- `Godot/`, `Assets/`: hình ảnh, âm thanh và sprite dùng trong game.

## Ghi chú Git

`.gitignore` bỏ qua cache Godot, thiết lập export cục bộ, thư mục build và prototype Game Over cũ. Các file trong `.godot/` đã được Git theo dõi từ trước; `.gitignore` không tự ngừng theo dõi chúng. Cần bỏ chúng khỏi Git index một lần để các thay đổi cache không xuất hiện trong commit tiếp theo.
