# 프로세스 · 서비스

## apt install 전에 update 를 해야하는 이유 · Day 3
- apt가 설치할 때 VM 안에 적어둔 패키지 목록을 보고 받아옴
- 이 때 해당 목록이 오래되었을 경우 옛날 버전 주소가 적혀있을 수 있음.

## nginx? · Day 3
엔진엑스.
웹 서버 소프트웨어 ( 정적 파일 제공 )

## ps로 프로세스 목록을 -f 자세히 봤을때 · Day 3
첫번째칸은 해당 프로세스를 실행한 사용자.
두번째칸은 PID. 즉, 프로세스의 번호
세번째 칸은 PPID. 즉, 부모 프로세스의 번호.

## nginx 설명 파일 (systemctl cat nginx) · Day 3
- PIDFile = master의 PID를 기록. systemd가 해당 파일을 확인하고 뭐가 master인지 확인
- ExecStartPre = 켜기 전 실행
- ExecStart = 시작할때 실행
- ExecReload = reload 할때 실행
각각 systemd에 의해 nginx가 각 동작을 할 때 systemd가 하는 명령.
공통적으로 /usr/sbin/nginx -g 'daemon on; master_process on;' 가 있는데,
  - nginx의 파일위치
  - -g옵션 : global로 설정파일말고 명령줄에서 설정을 추가로 지정한다는 의미 (설정파일에 반대로 적었을때 에러로 알려준다...)
  - daemon on 은 백그라운드로 실행해라
  - master_process on 은 master+worker 구조로 실행해라.
그리고 차이점은
  - ExecStartPre에 -t : 실행하지 말고 설정파일만 검사할 것.
  - ExecStartPre에 -q : 문제 없으면 조용히, 문제 있으면 에러만 출력
  - ExecReload의 -s reload : -s 옵션은 이미 돌고있는 master한테 신호(signal)을 보내라는 것. 뭐라고 보내냐면, reload(설정 다시 읽고 적용해라)

## nginx의 master, worker · Day 3
- master(root) : 설정 읽고, 80 포트 열고, worker 관리.
- worker(www-data) : 실제 요청 처리함.

## 프로그램의 통로 (FD) · Day 3, Day 4

### 프로그램이 출력을 내보내는 두 통로 · Day 3
- 1번 stdout (표준출력)
- 2번 stderr (표준에러)
데이터와 에러가 섞이지 않게 하기 위함.
그래서 stderr을 기록하고 싶으면
`2>&1`
-2번 통로를 1번 통로로 보내라
- &는 1이 파일이름이 아니라 통로 번호라는 표시

### FD 번호 · Day 4
| 번호 | 이름 | |
| --- | --- | --- |
| 0 | stdin | 들어오는 통로 |
| 1 | stdout | 결과 나가는 통로 |
| 2 | stderr | 에러 나가는 통로 |

- `sleep 3600 < big.bin` 의 `<` = 파일 열어서 0번 통로에 꽂아 줌 → lsof에 `0r`(0번, 읽기)로 보임
- 백그라운드(`&`)로 보내도 출력은 같은 터미널로 나옴 → 프롬프트 뒤에 붙어 보이면 Enter. 깔끔하게 하려면 `> /dev/null 2>&1 &`

---
- 프로세스 상태(`S` 칸의 R·S·D), top 화면 읽기 → cpu-memory.md
- nginx 로그, logrotate → logs.md
- 지웠는데 열려 있는 파일(`lsof +L1`) → storage.md

## 스스로 답해 볼 질문

**Q: restart와 reload의 차이를 PID로 설명하면?** (Day 3)
A: 
nginx의 경우 restart는 master와 worker 전부가 종료되었다가 새로 시작되는거고 reload는 새 worker들이 먼저 뜨고, 기존 worker들은 하던 일을 마무리하고 종료됨. 따라서 reload의 경우 서비스 중단 없이 설정 적용 가능.
또한 restart의 경우 master와 worker 모두 PID가 변경되지만 reload는 master의 PID는 유지되고 worker들의 PID만 변경됨.

**Q: enable만 하고 start를 안 하면 어떻게 되나요?** (Day 3)
A: enable은 부팅시 자동으로 시작하겠다고 등록하는 것이라 지금은 실행되지 않고 다음 재부팅 했을때부터 자동으로 켜진다. 
지금 바로 켜기 위해서는 start를 따로 하거나 enable --now를 써야함.
또 반대로 start만 하고 enable 하지 않으면 현재는 괜찮지만 서버 재부팅 후에는 자동 시작 되지 않아 켜지지 않는다.

