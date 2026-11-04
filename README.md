# Moni

記帳與飲食規劃的 Flutter 原型。目前只啟用 Android，畫面資料是內建假資料，記帳與建立目標會停在展示用的成功狀態。

## 畫面

- 首頁：今天可花金額、分類、目標進度、三餐入口
- 記帳：支出／收入、手動記帳、分類管理、本月報表
- Moni：對話與三餐計畫
- 目標：進行中、已完成、已暫停
- 我的：偏好與設定
- 飲食助理：三餐規劃、附近美食、用餐後記帳

## 執行

需要 Flutter SDK，以及一台已啟動的 Android 模擬器或實機。

```bash
flutter pub get
flutter emulators --launch Pixel_9_Pro
flutter run
```

模擬器視窗出現後再執行 `flutter run`。程式跑起來之後，在同一個終端機按 `r` 熱重載、`R` 熱重啟、`q` 結束。

## 測試

```bash
flutter test
```

## 目錄

```text
lib/
├── main.dart          # 進入點
├── app/               # 分頁與跨畫面狀態
├── data/              # 假資料
├── domain/            # 資料模型與金額格式
├── theme/             # 色票與文字樣式
└── ui/                # 畫面與記帳流程
```
