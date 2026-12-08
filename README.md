# Moni

記帳的 Flutter App，目前只啟用 Android，預設連到 Azure 上的 moni-api。

## 畫面

- 登入、註冊（各一頁）：信箱加密碼，註冊可填暱稱，註冊成功後回登入頁自己登入；登入狀態會記住，重開 App 不用重新登入
- 首頁：今天安心可花、本月預算、本月前三大支出分類、今日／本月收支，可設定與調整本月預算
- 記帳：支出／收入切換、依日期查帳、手動記一筆、長按刪除、分類管理（新增、刪除）
- 底部「登出」：暫時的做法，點了就登出

首頁的目標、一句話記帳、三餐規劃，以及 Moni 對話、目標、報表、我的，API 還做不到，已先從畫面拿掉。

## 執行

需要 Flutter SDK，以及一台已啟動的 Android 模擬器或實機。

```bash
flutter pub get
flutter emulators --launch Pixel_9_Pro
flutter run
```

模擬器視窗出現後再執行 `flutter run`。程式跑起來之後，在同一個終端機按 `r` 熱重載、`R` 熱重啟、`q` 結束。

### API 位置

預設連線至 `https://moni-api.yellowbush-65f992d5.southeastasia.azurecontainerapps.io`。本機開發時，Android 模擬器可透過以下設定連至電腦的 API：

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8077
```

實體手機連本機 API 時，將 `10.0.2.2` 換成電腦的區網 IP。目前 Android 仍允許明碼 HTTP，以支援本機開發。

## 測試

```bash
flutter test
```

測試用假的 HTTP 伺服器，涵蓋登入、註冊、記帳、刪除、token 過期自動換新、登出，不需要真的 API。

## 目錄

```text
lib/
├── main.dart          # 進入點，依登入狀態切換登入頁／主畫面
├── app/               # 登入狀態、分頁、分類清單
├── data/              # moni_api.dart：呼叫 API、保存與更新 token
├── domain/            # 資料模型、金額與日期格式
├── theme/             # 色票與文字樣式
└── ui/                # 畫面與記帳流程
```
