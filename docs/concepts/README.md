# concepts

내가 이해한 개념을 **주제별로** 모아 두는 곳. 같은 주제가 다른 날 또 나오면 그 파일에 덧붙이거나 고친다.

| 파일 | 내용 |
| --- | --- |
| [virtualization.md](virtualization.md) | VirtualBox NAT·Host-only, 포트포워딩, headless |
| [users-permissions.md](users-permissions.md) | 홈 폴더, 셸, 기본·보조 그룹, 권한 숫자, setgid |
| [ssh.md](ssh.md) | 접속 두 단계, 서버 키·사용자 키, passphrase, 비밀번호 로그인 끄기, sshd_config.d |
| [processes-services.md](processes-services.md) | apt, nginx, ps, systemd unit, master/worker, FD(stdin·stdout·stderr) |
| [logs.md](logs.md) | journalctl, 시간대, 서버 시계(chrony), nginx 로그, logrotate |
| [cpu-memory.md](cpu-memory.md) | Load vs CPU, D 상태, top, cache·swap, free vs available, OOM, VM vs RSS |
| [storage.md](storage.md) | 디스크 구조, LVM, df·lsblk·du, inode, 지웠는데 안 줄어드는 파일, 하드 링크 |
| [network.md](network.md) | IP·포트, ss, DNS·route·DHCP, 네트워크 증상 구분, curl -v |

## 규칙
- 섹션 제목 끝의 `· Day N` = 처음 배운 날
- 스스로 답해 볼 질문은 각 파일 맨 아래에 `(Day N)`을 붙여서 모은다
- 같은 내용은 한 곳에만. 다른 파일에는 `→ 파일명` 한 줄만
- daily 일지에서는 링크만 건다 (예: `→ docs/concepts/storage.md`)
- 장애 기록은 docs/incidents/에 따로 (예: 2026-12-05-kernel-panic.md)

