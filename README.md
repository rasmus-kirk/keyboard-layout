# My custom keyboard layout

My custom keyboard layout, which is the standard American ISO-105 keyboard layout, with the following modifications:

- `CapsLock + h`: Left
- `CapsLock + j`: Down
- `CapsLock + k`: Up
- `CapsLock + l`: Right
- `CapsLock + ;`: Escape
- `CapsLock + u`: Backspace
- `CapsLock + Space`: Enter
- `CapsLock + n`: Page Down
- `CapsLock + m`: Page Up
- `CapsLock + i`: æ
- `CapsLock + o`: ø
- `CapsLock + p`: å
- `CapsLock + I`: Æ
- `CapsLock + O`: Ø
- `CapsLock + P`: Å
- `LeftShift + RightShift`: Caps Lock
- `<`, the ISO key left of `z`: Shift + CapsLock

![Keyboard Layout](./keyboard-layout.png)

Compiled using [klfc](https://github.com/39aldo39/klfc)

- Build with nix: `nix build github:rasmus-kirk/keyboard-layout`
- Install my layout with nix (on a non-nixos system): `nix run github:rasmus-kirk/keyboard-layout`
- Install the alternative Cetti layout with nix: `nix run github:rasmus-kirk/keyboard-layout#zi`
