# アプリの機能について
- 自己位置推定機能（ARKit）
- WebSocketによる、同ネットワークのデバイスへの自己位置推定結果の送信機能
- 自己位置推定値のキャリブレーション機能
- 自己位置推定値のログ機能
- 黒板の4隅等、4点のマーキング機能（マーキング後は、自己位置推定の位置座標が4隅の中心点からの相対座標になります）
- エラーログの表示機能

# セットアップ方法

## XCode（推奨）
（これらの手順はXCodeバージョン15.4以降でテストされています）

### iOSアプリのビルド方法
1. **Xcodeでの設定**
   - Xcodeでプロジェクトを開きます。
   - 必要に応じて、プロジェクトの設定やターゲットの構成を調整します。

2. **アプリの実行**
   - 実機に接続してプロジェクトをビルドし、アプリを実行します。
   - USBまたはネットワークを介して実際のiOSデバイスに接続し、プロジェクトを実行します。

### WebSocketを使用したUnityへのデータ送信
- このプロジェクトでは、WebSocketを使用してPC上のUnityにデータを送信します。

### PCのローカルIPアドレスの設定
1. **iOSアプリ内での設定**
   - iOSアプリには、PCのローカルIPアドレスを入力するためのテキストフィールドが用意されています。
   - このテキストフィールドにPCのIPアドレスを入力し、WebSocketの接続先を変更することができます。

## Unity側の設定
1. **DLLファイルのダウンロード**
   - UnityでWebSocketSharpを使用するには、NuGetからWebSocketSharpのDLLファイルをダウンロードしてUnityプロジェクトに追加する必要があります。
   - 以下の手順でDLLファイルを取得してください：
     1. [NuGet WebSocketSharp](https://www.nuget.org/packages/WebSocketSharp) ページにアクセスします。
     2. ページ右側の「Download package」をクリックして`.nupkg`ファイルをダウンロードします。
     3. `.nupkg`ファイルをZIPファイルとして解凍し、`lib/netstandard2.0`フォルダ内にある`websocket-sharp.dll`を取得します。
     4. ダウンロードした`websocket-sharp.dll`をUnityプロジェクトの `Assets/Plugins` フォルダにコピーしてください。

2. **WebSocketServerScript.csのアタッチ**
   - Unityプロジェクト内に、空のゲームオブジェクトを作成し、当リポジトリ内の`WebSocketServerScript.cs`をアタッチします。
   - アタッチしたゲームオブジェクトがアクティブになっていることを確認してください。

## トラブルシューティング
- **WebSocket接続が失敗する場合**
  - PCのローカルIPアドレスが正しく設定されているか確認してください。
  - PCとiOSデバイスが同じネットワークに接続されていることを確認してください。

## 動作デモ

https://github.com/user-attachments/assets/42e7912b-418e-4761-856e-d8382fbf0aa2

