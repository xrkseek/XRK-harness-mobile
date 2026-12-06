# v0.8.28

相对 v0.8.27：壳与引擎同号；本机听写可用（原生麦 → guest SenseVoice + sherpa）；设置球「语音输入」直达 ASR 卡；占麦时有明确 toast。同号重发：补齐 en/ja 占麦文案，修好 PluginCard / AskDictation 语法损坏后再打进 guest 引擎。

## 壳

* 设置球恢复「语音输入」入口，打开 Host 插件并展开 ASR。
* 快捷面板可滚动，小屏不再裁掉末行。

## 引擎

* guest runtime 使用本版 harness-cli；硬装 sherpa-onnx；模型目录 `{XRK_HOME}/voice/sensevoice/`。
* 麦克风被其他应用占用时提示明确，不再静默失败。
