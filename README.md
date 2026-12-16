# Spoken Replies for Skydive

A macOS voice companion for Skydive that speaks text entered in its own field using the local Kokoro Heart voice. It does not capture the screen or system audio. It is not a native Skydive or ChatGPT integration: a person or desktop assistant must focus the app, enter each reply, and submit it.

## Requirements
- Apple Silicon Mac with macOS 15 or later.
- Xcode 26 or later, Swift 6.2 or later, and Apple's Metal Toolchain. Tested with Xcode 27.3 on Apple Silicon.
- Internet for Swift package dependencies from GitHub and the initial Kokoro model download from Hugging Face (about 210 MB). Once cached, inference is local.

If Metal is missing, install Apple's component with `xcodebuild -downloadComponent MetalToolchain` and select Xcode with `xcode-select` if needed.

## Build
From the project directory run `bash ./build-app.sh`, then open `dist/Spoken Replies.app`. The script builds and ad-hoc signs the app; it is not notarized.

## Use
Click the floating icon to open the input. Enter text and press Return or Speak; the window hides after submission. Click the icon to reopen it, or close the window to hide it. Use the Dock menu to quit. The first voice load can take longer; wait for speech or an error. A later submission cancels the previous speech. Only the Kokoro Heart voice is configured.

## Privacy and limitations
This version does not use screen capture or request screen/system-audio recording permission. Text is passed to the local synthesizer, not intentionally sent to a speech service. Dependencies download the model on first use. Review the source and dependencies before use; this prototype is not a privacy guarantee.
There is no automatic response feed, queue, or native assistant connection. Focus must be switched for each reply. Timing varies, particularly on a cold start.

## Dependencies
Built with Apple's AppKit and AVFoundation and [mattmireles/kokoro-coreml](https://github.com/mattmireles/kokoro-coreml), pinned in Package.swift. The package and its dependencies obtain Kokoro model resources from Hugging Face. See upstream projects for licenses, model terms, and setup details.
