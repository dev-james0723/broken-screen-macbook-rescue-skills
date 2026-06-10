# Language Quick Starts

Choose language: [繁體中文](#繁體中文) | [简体中文](#简体中文) | [English](#english) | [Español](#español) | [日本語](#日本語) | [Português](#português) | [हिन्दी](#हिन्दी) | [العربية](#العربية)

## 繁體中文

用途：幫壞屏 MacBook 喺登入後，用鍵盤熱鍵或自動 retry 連接 iPad Sidecar。

快速流程：
1. 盡量讓 Mac 睡眠，不要關機。
2. 喚醒後用 Touch ID 解鎖；如果剛重開機，可能要盲打密碼。
3. 等語音提示，或按 `Command + Option + Control + I`。
4. 成功時 iPad 會成為 Sidecar 顯示器；失敗可看 `~/Desktop/sidecar-rescue.log`。

限制：未登入、FileVault、真正 login screen 不是 Hammerspoon 可以可靠控制的範圍。

## 简体中文

用途：帮助坏屏 MacBook 在登录后用键盘快捷键或自动重试连接 iPad Sidecar。

快速流程：
1. 尽量睡眠，不要关机。
2. 唤醒后用 Touch ID 解锁；重启后可能需要盲输密码。
3. 等语音提示，或按 `Command + Option + Control + I`。
4. 成功后 iPad 会成为 Sidecar 显示器；失败请看 `~/Desktop/sidecar-rescue.log`。

限制：未登录、FileVault、真正登录界面不适合依赖 Hammerspoon 自动化。

## English

Purpose: recover a broken-screen MacBook after login by connecting an iPad as a Sidecar display.

Quick flow:
1. Prefer sleep over shutdown.
2. Wake and unlock with Touch ID; after restart, blind password entry may be required.
3. Wait for spoken feedback or press `Command + Option + Control + I`.
4. If successful, the iPad becomes the Sidecar display. Check `~/Desktop/sidecar-rescue.log` on failure.

Limit: Hammerspoon cannot reliably control the real login screen before the user session exists.

## Español

Objetivo: recuperar un MacBook con pantalla dañada después de iniciar sesión usando un iPad como pantalla Sidecar.

Pasos:
1. Usa reposo en lugar de apagar.
2. Despierta el Mac y desbloquea con Touch ID; tras reiniciar quizá debas escribir la contraseña a ciegas.
3. Espera la voz de estado o pulsa `Command + Option + Control + I`.
4. Si funciona, el iPad se convierte en pantalla Sidecar. Si falla, revisa `~/Desktop/sidecar-rescue.log`.

Límite: Hammerspoon no controla de forma fiable la pantalla de inicio de sesión.

## 日本語

目的：ログイン後、画面が壊れた MacBook を iPad Sidecar で操作できるようにする。

手順：
1. シャットダウンではなくスリープを使う。
2. 起動後に Touch ID でロック解除する。再起動後はパスワード入力が必要な場合がある。
3. 音声フィードバックを待つか、`Command + Option + Control + I` を押す。
4. 成功すると iPad が Sidecar ディスプレイになる。失敗時は `~/Desktop/sidecar-rescue.log` を確認する。

制限：ログイン前の画面は Hammerspoon で確実には操作できない。

## Português

Objetivo: recuperar um MacBook com tela quebrada, após login, usando o iPad como monitor Sidecar.

Passos:
1. Prefira suspender em vez de desligar.
2. Acorde e desbloqueie com Touch ID; depois de reiniciar, talvez seja preciso digitar a senha às cegas.
3. Aguarde o aviso por voz ou pressione `Command + Option + Control + I`.
4. Se funcionar, o iPad vira a tela Sidecar. Se falhar, veja `~/Desktop/sidecar-rescue.log`.

Limite: Hammerspoon não controla com segurança a tela de login.

## हिन्दी

उद्देश्य: लॉगिन के बाद खराब स्क्रीन वाले MacBook को iPad Sidecar डिस्प्ले से एक्सेस करना।

कदम:
1. शटडाउन के बजाय Sleep का उपयोग करें।
2. Wake करें और Touch ID से unlock करें; restart के बाद password blind type करना पड़ सकता है।
3. आवाज़ का status सुनें या `Command + Option + Control + I` दबाएँ।
4. सफल होने पर iPad Sidecar display बन जाएगा। failure पर `~/Desktop/sidecar-rescue.log` देखें।

सीमा: login screen से पहले Hammerspoon भरोसेमंद automation नहीं चला सकता।

## العربية

الهدف: استخدام iPad كشاشة Sidecar بعد تسجيل الدخول إلى MacBook ذي شاشة معطلة.

الخطوات:
1. استخدم وضع السكون بدلاً من إيقاف التشغيل.
2. أيقظ الجهاز وافتحه عبر Touch ID؛ بعد إعادة التشغيل قد تحتاج إلى كتابة كلمة المرور بدون رؤية الشاشة.
3. انتظر التنبيه الصوتي أو اضغط `Command + Option + Control + I`.
4. عند النجاح يصبح iPad شاشة Sidecar. عند الفشل راجع `~/Desktop/sidecar-rescue.log`.

الحد: لا يمكن الاعتماد على Hammerspoon للتحكم في شاشة تسجيل الدخول قبل بدء جلسة المستخدم.
