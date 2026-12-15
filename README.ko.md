# MacRenkuOS

[English](README.md)

[RenkuOS](https://github.com/rainygirl/renkuos-arm64)를 Apple Silicon에서,
터미널에서, 명령어 한 줄로 실행합니다.

![QEMU로 실행 중인 RenkuOS arm64](docs/screenshot.png)

## 설치

```sh
curl -fsSL https://raw.githubusercontent.com/rainygirl/MacRenkuOS/main/macrenkuos.sh | bash
```

Homebrew와 QEMU가 없으면 먼저 물어보고 설치하고, 처음 실행할 때 라이브
ISO를 받은 뒤 바로 전체화면 RenkuOS 데스크탑으로 부팅합니다. `.app`도
`.dmg`도, Gatekeeper/노터라이제이션 절차도 없습니다. 실행하면 `renkuos`
명령어도 함께 설치되므로, 다음부터는 이렇게만 실행하면 됩니다:

```sh
renkuos
```

## 요구 사항

- Apple Silicon Mac, macOS 13 이상.
- 처음 실행할 때 인터넷 연결 필요 (Homebrew/QEMU 설치, 런처 파일 가져오기,
  라이브 ISO(~310MB) 다운로드용).

## 사용하기

실행할 때마다 같은 라이브 미디어로 부팅합니다. 설치할 것도 거쳐야 할 화면도
없습니다. 시스템에 쓴 내용은 qcow2 오버레이에, 홈 폴더는 별도 디스크에 남고,
둘 다 `~/Library/Application Support/Renku`에 있습니다.

- **종료하면 세션이 저장됩니다.** 창을 닫거나 Cmd-Q를 누르면 RenkuOS를 그대로
  저장하고, 다음 `renkuos`에서 몇 초 만에 이어집니다. 완전히 끄려면 Deskbar >
  Shut Down을 씁니다.
- **업데이트.** 새 릴리스는 RenkuOS가 실행되는 동안 내려받아 두었다가, 다음에
  RenkuOS 안에서 끌 때 바꿔 넣습니다. 홈 폴더와 설치한 앱은 그대로입니다.
- `renkuos --status`로 릴리스·디스크·저장된 세션을 보고,
  `renkuos --restore`로 마지막 정상 종료 때 남긴 복사본을 부팅합니다.

## 공유 폴더

- RenkuOS가 실행되는 동안 홈 폴더가 Finder의 "위치"에 **RenkuOS**로
  나타납니다. `RENKU_SHARE=0 renkuos`로 끕니다.
- 반대로 맥의 `~/RenkuOS`가 RenkuOS에서 **Mac** 볼륨(`/Mac`)이 됩니다.
  `RENKU_MAC_FOLDER=0 renkuos`로 끕니다.
- Finder에서 창으로 끌어다 놓은 파일은 놓은 자리의 RenkuOS 폴더 창으로 들어갑니다.
