# Security

English Chunks は個人の学習用プロジェクトです。

## 守っていること

- 学習データとAPIキーは利用者のブラウザ内（localStorage）にだけ保存され、このサイトのサーバーには送られません。
- APIキーが送られる先は、利用者が設定した Anthropic API（`api.anthropic.com`）と ElevenLabs（`api.elevenlabs.io`）だけです。ページの Content-Security-Policy で、それ以外への通信はブラウザが拒否します。
- すべての変更に対して、自動の整合性チェック（`.github/integrity/check.sh`）が走ります。通信先の追加、CSP の変更、危険なコードパターン、許可リスト外のファイルを検出すると失敗します。

## 問題を見つけたら

公開の Issue には書かず、GitHub の「Report a vulnerability」（Private vulnerability reporting）から連絡してください。
