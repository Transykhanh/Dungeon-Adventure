# Dungeon Adventure

Dungeon Adventure là game hành động khám phá hầm ngục góc nhìn từ trên xuống, làm bằng **Godot 4.7**. Người chơi chiến đấu với quái vật, dùng bốn kỹ năng, mở rương, thu thập Coin và Gem, rồi lần lượt đối đầu với Golem và Demon.

## Yêu cầu

- Máy tính Windows, macOS hoặc Linux.
- **Godot Engine 4.7 Standard** (không cần bản .NET vì dự án dùng GDScript).
- Git nếu muốn tải dự án bằng dòng lệnh.
- Không cần cài plugin hoặc thư viện ngoài. Godot sẽ tự nhập tài nguyên khi mở dự án lần đầu.

## Cài Godot và mở dự án

1. Tải Godot 4.7 Standard từ [trang tải Godot](https://godotengine.org/download/), sau đó giải nén/chạy ứng dụng Godot. Godot có thể chạy trực tiếp, không cần trình cài đặt riêng.
2. Lấy mã nguồn dự án theo một trong hai cách:

   - **Tải ZIP:** tải hoặc giải nén toàn bộ thư mục dự án vào máy. Giữ nguyên cấu trúc các thư mục và tệp.
   - **Dùng Git:** mở Terminal/PowerShell tại thư mục muốn lưu dự án và chạy:

	 ```bash
	 git clone <URL-repository>
	 ```

	 Thay `<URL-repository>` bằng địa chỉ Git thật của dự án, rồi mở thư mục vừa tải.

3. Mở **Godot Project Manager** → chọn **Import** → duyệt đến thư mục dự án → chọn tệp `project.godot` → **Import & Edit**.
4. Chờ Godot quét và nhập tài nguyên ở lần mở đầu tiên. Không di chuyển riêng lẻ các tệp ảnh, âm thanh, scene hoặc script ra khỏi thư mục của chúng.
5. Nhấn **F6** để chạy scene hiện đang mở, hoặc **F5** để chạy dự án từ menu chính. Nút **Play** đưa người chơi vào màn 1.

Có thể chạy bằng dòng lệnh nếu đã thêm Godot vào `PATH`:

```bash
godot --path <duong-dan-den-thu-muc-du-an>
```

## Cách chơi

### Điều khiển trên máy tính

| Phím | Chức năng |
| --- | --- |
| `W`, `A`, `S`, `D` hoặc phím mũi tên | Di chuyển |
| `Shift` | Chạy nhanh khi di chuyển |
| `Space` hoặc `Enter` | Nhảy, giúp né đòn trong lúc nhảy |
| `J` hoặc chuột trái | Đánh thường bằng kiếm |
| `1`, `2`, `3`, `4` | Dùng kỹ năng tương ứng |
| `E` | Mở rương hoặc đi qua cổng khi đứng gần |
| `Esc` | Tạm dừng/mở lại trò chơi; trong menu tạm dừng có thể trở về menu chính |

Đòn đánh và kỹ năng có hướng: hãy quay mặt về phía mục tiêu và đứng đủ gần. Các kỹ năng có thời gian hồi chiêu; HUD phía dưới hiển thị trạng thái **READY** hoặc số giây còn lại. Thanh HP nằm góc trên trái, Coin/Gem ở góc trên phải và thanh máu boss xuất hiện khi boss ở gần.

### Bốn kỹ năng

| Phím | Kỹ năng | Sát thương | Phạm vi | Hồi chiêu |
| --- | --- | ---: | ---: | ---: |
| `1` | Chém thường | 2 | 58 | 1 giây |
| `2` | Chém xuống | 4 | 82 | 2,5 giây |
| `3` | Chém xoay (tấn công vùng) | 6 | 108 | 5 giây |
| `4` | Đường kiếm xuyên khu vực | 8 | 140 | 8 giây |

Kỹ năng `3` đánh trúng nhiều mục tiêu xung quanh người chơi; các kỹ năng còn lại tấn công theo hướng nhân vật đang quay mặt. Khi một kỹ năng đang hồi, HUD sẽ hiển thị thời gian còn lại thay vì **READY**.

### Mục tiêu và vật phẩm

1. Khám phá hầm ngục, né đòn và đánh bại quái. Kẻ địch có thể đuổi theo, tấn công và làm giảm HP.
2. Đánh rương/thùng bằng kiếm để phá thùng; đứng gần rương và nhấn `E` để mở. Thu thập Coin, Gem và vật phẩm hồi máu bằng cách đi qua chúng.
3. Tìm và hạ **Golem** ở màn 1. Cổng dịch chuyển xuất hiện sau khi boss bị đánh bại; đến gần và nhấn `E` để sang màn 2.
4. Vượt qua màn 2 và đánh bại **Demon** để đến màn hình chiến thắng. Nếu HP về 0, màn hình Game Over cho phép chơi lại hoặc về menu.

### Điều khiển cảm ứng

Các màn chơi có nút cảm ứng cho di chuyển, nhảy, đánh, bốn kỹ năng và tương tác. Nút `E` chỉ hiện khi người chơi ở gần một vật thể có thể tương tác. Có thể xuất Android APK từ preset Android trong **Project → Export**; cần cài Android build template và cấu hình Android SDK/JDK trong Editor Settings trước khi export.

## Nội dung dự án

- `main.tscn`, `main.gd`: menu chính, nút Play/Exit và bật/tắt nhạc nền.
- `world.tscn`, `world.gd`: màn 1; Golem và cổng mở đường sang màn 2.
- `Level2.tscn`: màn 2 với Demon boss, quái, cạm bẫy và điều khiển cảm ứng.
- `Player/`, `Enemies/`, `Goblin/`, `Ghost/`, `Skeleton/`, `Slime/`, `quai/`, `Golem/`, `DemonBoss/`: nhân vật, quái thường và boss.
- `Items/`, `skill/`, `HUD/`, `MobileControls/`: vật phẩm, kỹ năng/hiệu ứng, giao diện và nút cảm ứng.
- `GameOver/`, `Victory.tscn`: các màn hình kết thúc lượt chơi.
- `Godot/`: sprite sheet, metadata animation và tài nguyên hình ảnh/âm thanh của dự án.
- `addons/virtual_joystick_DX/`: addon điều khiển cảm ứng được lưu trong repository và bật trong `project.godot`.
- `project.godot`: cấu hình dự án, scene khởi động và thiết lập input.

## Đóng góp và tài nguyên

Giữ các tệp nguồn, scene, hình ảnh, âm thanh và tệp `.import` cùng vị trí tương đối để đường dẫn tài nguyên trong Godot hoạt động. Thư mục `.godot/` là cache được tạo lại tự động. Nếu repository được cập nhật, lấy thay đổi mới bằng `git pull` trong thư mục dự án.
