# 로그 · 시간

## 로그와 시간대 · Day 2

- `journalctl` = systemd가 모아 둔 시스템 로그를 읽는 도구. `-- No entries --`는 오류가 아니라 조건에 맞는 로그가 없다는 뜻
- 서버 시간대가 `Etc/UTC`라 로그 시간이 한국보다 9시간 느림 → 시간으로 찾을 때 9시간 빼거나 `Asia/Seoul`을 붙임
- Day 1 첫 접속 실패 원인: `Timeout before authentication` = 비밀번호 입력창에서 2분(LoginGraceTime 120초) 넘게 입력 안 해서 서버가 끊음

## 서버 시계 · Day 4
- OOM 로그 시각이 실제랑 8시간 차이났음 → 밤새 노트북 절전 → VM도 얼어붙었다가 깨어나면서 시계가 뒤처짐
- `timedatectl`의 `synchronized: yes` = **마지막으로 확인했을 때** 맞았다는 뜻. 지금도 맞다는 보장 아님
- 이 Ubuntu는 시간 맞추는 게 systemd-timesyncd가 아니라 **chrony**
  - `chronyc tracking`의 `Ref time` = 마지막으로 확인한 시각
  - `sudo systemctl restart chrony` → 크게 틀려 있으면 시작할 때 한 번에 맞춤
- 시계 틀리면 로그 시각이 전부 틀림 → 로그 시각 믿기 전에 서버 시계부터 확인

## nginx의 로그 · Day 3
- /var/log/nginx/access.log
- /var/log/nginx/error.log : 404는 정상응답이라 여기에 찍히지 않음
- journal (journalctl -u nginx) : systemd가 본 서비스 상태 변화

- nginx access.log의 기본 로그 형식
10.0.2.2 - - [03/Dec/2026:09:37:32 +0000] "GET /not-found HTTP/1.1" 404 197 "-" "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36"
  - 처음부터 요청한 IP(NAT Gateway 주소), 거의안쓰는옛날필드, http 인증한 사용자이름(없어서 -), 시간, 요청내용(방식=GET, 경로=/not-found, 프로토콜=HTTP/1.1), 상태코드, 응답크기, 어떤페이지에서 링크타고 왔는지(주소창에 직접쳐서 "-"), 요청한 프로그램.

- 304 상태코드 = Not Modified. 가지고있는걸로 처리 가능. 즉, 본문 안보냄.

- journalctl 형식
Dec 03 06:51:24 app-01 systemd[1]: Starting nginx.service - A high performance web server and a reverse proxy server...
  - 언제, 어떤서버, 누가[PID], 무슨내용
  - 즉, PID 1번인 systemd가 남긴 기록. 
  - restart의 경우 순서가
    1. Stopping(끄는중) -> 2. Deactivated successfully (성공적으로 비활성화됨) -> 3. Stopped(꺼짐 완료) -> 4. Starting(켜는 중) -> 5. Started (켜짐 완료)

## 로그 로테이션 · Day 3
로그 파일이 끝없이 커지지 않게 주기적으로 파일을 바꿔 끼워주는 프로그램 = logrotate : 하루 한번 logrotate 프로그램이 자동 실행 됨.
관련 설정파일 경로 : /etc/logrotate.d/nginx
  - daily = 마지막 로테이션 후 하루가 지났으면 돌림.
  - rotate 14 = 14개까지만 보관하고 더 오래된건 삭제
  - compress = 14개 보관하는 것 중 옛날 파일은 gzip으로 압축
  - delaycompress = 바로 직전에 쓰던건 압축 안함
  - missingok = 로그 파일이 없어도 에러내지말것
  - notifempty = 로그 파일 내용 없으면 그냥 넘어갈것
  - sharedscripts = prerotate와 postrotate 스크립트를 시작전에, 다 끝나고 딱 한번씩만 실행하기 (각 파일마다 하지 말고)
  - create 0640 www-data adm = 0640 권한, www-data 사용자, adm 그룹으로 새 로그파일 생성

---
- 커널 로그(`journalctl -k`)로 OOM 흔적 찾기 → cpu-memory.md
- 열려 있는 로그를 지웠을 때, `postrotate`가 하는 일 → storage.md "찾고 해결하기"

## 스스로 답해 볼 질문

**Q: 로그가 디스크를 가득 채우지 않게 막는 장치는?** (Day 3)
A: 로그 로테이팅. 하루마다 시스템에서 자동으로 돌아가기 때문.
-> 첨삭 : logrotate. 로그를 주기적으로(nginx는 daily) 새 파일로 바꾸고, 지난 로그는 압축(compress)하고, 정해진 개수(rotate 14)를 넘으면 삭제한다. 그래서 로그가 차지하는 용량에 상한이 생긴다.

