# 명령어 정리 (Linux / PowerShell)

- Linux = VM(Ubuntu) 안에서, PowerShell = 내 노트북(Windows)에서
- 짝이 없는 건 한쪽만 적음

---

## 0. 공통 문법

### 결과를 다음 명령으로 넘기기 `|`
- Linux, PowerShell 둘 다 `|` 사용

### 앞 명령이 성공했을 때만 뒤 명령 실행 `&&`
- Linux: `명령1 && 명령2`
- PowerShell: 7 이상에서만 `&&` 가능. 5.1(기본 Windows PowerShell)은 안 됨

### 화면에도 보여 주고 파일에도 저장
- Linux: `명령 | tee 파일`
- PowerShell: `명령 | Tee-Object 파일` (`tee`라고 써도 됨)

### 도움말 보기
- Linux: `명령 --help`, `man 명령`
- PowerShell: `Get-Help 명령`

### > 문법
>, >>
- > 는 덮어쓰기
- >>는 이어 붙여 쓰기

### 백그라운드 실행 `&`
- 명령어 끝에 `&`를 붙이면 백그라운드에서 실행
- 이때 실행중인 작업을 확인하기 : `jobs`
  - 현재 작업은 +, 이전 작업은 -
- 프로세스 확인 : `pgrep -a 프로세스명`
- 해당 작업 종료 : `kill PID`

### 명령어 종료 상태 확인
`echo $?`
- $? : 직전에 실행한 명령어의 종료 상태코드
- 0일시 성공, 0이 아닐때 실패 또는 특정 상황


---

## 1. 파일 · 디렉터리

### 디렉터리 만들기 (중간 경로까지)
- Linux: `mkdir -p 경로`
  - 중간 경로 없으면 만들고, 이미 있어도 에러 안 남
- PowerShell: `New-Item -ItemType Directory -Force 경로`
  - PowerShell의 `mkdir`도 중간 경로는 알아서 만들어 줌

### 파일 내용 보기
- Linux: `cat 파일이름`
  - concatenate
- PowerShell: `Get-Content 파일` (`cat`, `type`이라고 써도 됨)

### 마지막 몇 줄 보기 / 실시간으로 계속 보기
- Linux:
  - `tail -n 10 파일` : 마지막 10줄
  - `tail -f 파일` : 끝에 새로 생기는 줄을 실시간으로 계속 보여줌 (로그 볼 때)
- PowerShell:
  - `Get-Content 파일 -Tail 10`
  - `Get-Content 파일 -Tail 10 -Wait` : `tail -f`와 같음

### ssh로 파일 복사해 오기
- Linux, PowerShell 둘 다: `scp -P 2222 -r 원격주소:경로 .`
  - scp : ssh 기반 파일 복사 명령어.
  - -P : 원격 서버의 포트 (대문자 P. ssh는 소문자 -p라서 헷갈림 주의) 를 지정.
  - -r : 폴더째 복사
  - . : 지금 있는 폴더로
  - 나열 순서는 scp 원본 목적지

### 소유자 / 그룹 변경 (Linux 전용)
`sudo chown 소유자:그룹 파일이나폴더`

### 권한 변경 (Linux 전용)
`sudo chmod 권한숫자 파일이나폴더`
- 예: 700 = 나만 읽기·쓰기·실행, 600 = 나만 읽기·쓰기
`sudo chmod +x ~/break.sh`
- 해당 파일/폴더의 user, group, others에 전부 실행(x) 권한을 더해주기

### 파일 문법 검사
`bash -n ~/break.sh`
- 실행하지 않고 문법 오류만 검사

## 파일 종류 판별
`file ~/break.sh`
- 파일 헤더나 내용을 기준으로 실제 해당 파일의 종류 판단.(sh인지 이미지인지 기타등등..)

## 파일 정보 확인
`sudo stat /var/tmp/.cache-data.bin`
- stat : 파일의 상세 정보를 보여줌. 바뀐 시각을 초단위로 볼 수 있음.

## 폴더 안 목록 보기
`sudo ls -lhA /var/tmp`
- -A : 숨김파일까지 보기
- -l : 자세히
- -h : 크기를 K, M, G로 보기

## 조건에 맞는 파일 찾기
`sudo find /etc /var/www -mmin -30`
- find 경로 조건 (여기서는 /etc 하위와 /var/www 하위 둘다. 경로는 여러개 가능)
- -mmin -30 : 30분 안에 내용이 바뀐 파일 검색
- -cmin -30 : 30분 안에 내용이나 권한, 주인이 바뀐 파일 검색


---

## 2. 문자열 검색 · 가공

### 문자열이 들어간 줄 찾기
- Linux: `grep -ri 검색할문자열 파일이나폴더`
  - -r : 폴더 안 모든 파일 검색
  - -i : 대소문자 무시
  - -A3 : 찾은 줄 뒤로 3줄 더 (After)
  - 권한 필요한 파일이면 앞에 `sudo`
  - -n : 일치하는 줄 표시할 때 파일 내 줄 번호도 같이 표시
- PowerShell: `Select-String 검색할문자열 파일`
  - 기본이 대소문자 무시
  - 폴더 전체: `Get-ChildItem 폴더 -Recurse -File | Select-String 검색할문자열`
  - `-Context 0,3` : 찾은 줄 뒤로 3줄 더 (`grep -A3`과 같음)
  - `Select-String "^NIC [12]:"`
    - "" 안은 정규식
    - ^ : 줄의 맨 앞
    - [12] : 1 또는 2


### 칸 나눠서 원하는 칸만 뽑기 (Linux)
`awk -F: '조건 {print $1, $3}'`
- -F: : `:` 기준으로 칸 나누기
- $1, $3 : 1번째, 3번째 칸


---

## 3. 시스템 정보

### OS 버전 확인
- Linux: `cat /etc/os-release`
- PowerShell: `Get-ComputerInfo -Property OsName, OsVersion`

### 커널 버전 (Linux)
`uname -r` : 지금 실행 중인 커널 버전

### 켜진 지 얼마나 됐나
- Linux: `uptime`
- PowerShell: `(Get-CimInstance Win32_OperatingSystem).LastBootUpTime` : 마지막 부팅 시각

### 네트워크 장치에 대한 IP 주소 및 네트워크 경로 확인
- Linux: 
  - `ip -br addr` : 네트워크 카드들의 IP 주소 확인 
  - `ip route` : 네트워크 경로 확인
- PowerShell: 
  - `ipconfig`, `Get-NetIPAddress` : IP 주소 확인 
  - `Get-NetRoute` : 네트워크 경로 확인

### 디스크 용량
- Linux: `df -h /` (-h : KB, MB, GB처럼 읽기 쉬운 단위)
- PowerShell: `Get-PSDrive C`

### 호스트 이름 등 요약 (Linux)
`hostnamectl`

### 시스템 정보 한 번에 저장 (Linux)
명령 7개를 차례로 실행해서, 명령 이름과 결과를 한 파일에 저장한다.
```bash
for c in "cat /etc/os-release" "uname -r" "hostnamectl" "uptime" "ip -br addr" "ip route" "df -h /"; do
  echo "\$ $c"; eval "$c"; echo
done | tee ~/evidence/day01/system.txt
```

### 메모리 요약
`free -h`

### 연결된 블록 장치와 계층 구조를 트리 형태로 표시
`lsblk`
- RO : 읽기 전용 여부 ( 1 = 읽기 전용, 0 = 읽기/쓰기)
- Type : 장치종류 -> loop, disk, part, lvm, rom
  - loop? 파일을 블록장치처럼 쓰기 위해 만든 가상 장치

### 디스크 장치 확인
`df -hT`
- disk free
- 파일시스템마다 얼마나 찼는지 확인
- -T : 파일시스템 종류도 같이 표시
- -h : GB, MB 처럼 읽기 편하게 표시

## 네트워크 설정 임시 적용
`sudo netplan try` 
- 네트워크 설정을 임시로 적용. 120초 안에 Enter를 누르면 확정, 안 누르면 원래대로 되돌아감




---

## 4. 패키지 · 업데이트 (Linux)

- `sudo apt update` : 패키지 목록 갱신 (아직 설치는 안 함)
- `sudo apt upgrade` : 실제 업그레이드
- `cat /var/run/reboot-required` : 파일이 있으면 재부팅 필요 (커널 등이 업그레이드됐다는 뜻)




---

## 5. 서비스 관리

### systemctl : systemd에게 서비스 관련 일을 시킴

### 서비스 상태 보기
- Linux: `systemctl status 서비스이름`
  - 켜져 있는지, 언제부터 켜져 있었는지, 최근 로그 10줄
  - `--no-pager` : 페이지 화면 없이 바로 출력 (파일로 저장할 때 필요)
  - 예: `systemctl status ssh --no-pager | tee ~/evidence/day01/ssh-status.txt`
- PowerShell: `Get-Service 서비스이름` (Windows 서비스)

### 부팅 시 자동으로 켜지게 + 지금 켜기 (Linux)
`sudo systemctl enable --now nginx`
- enable : 부팅 시 자동으로 켜지게 등록
- --now : 등록하면서 지금 바로 켜기

### 설정 변경 적용 (Linux)
`sudo systemctl reload 서비스이름`
- 서비스를 끄지 않고 설정만 다시 읽게 함

### 서비스 종료
`sudo systemctl stop nginx`

### 서비스 시작
`sudo systemctl start nginx`

### 검사 통과했을 때만 reload (Linux)
`sudo nginx -t && sudo systemctl reload nginx`

### 서비스 로그 검색 (Linux)
`sudo journalctl -u ssh --since "2026-12-01 21:45" --until "2026-12-01 22:00"`
- journalctl : systemd가 관리하는 서비스들의 로그를 보는 명령
- -u : 해당 서비스 로그만
- --since / --until : 시간 범위
`sudo journalctl -u nginx -n 5 --no-pager`
- -n 5 : 가장 최근 로그 5줄만 출력
- --no-pager : 페이지 단위로 보여주지 않고 한번에 출력

### 설정 문법 검사 (Linux)
- `sudo sshd -t` : ssh 설정 검사
- `sudo nginx -t` : nginx 설정 검사

### 설정 확인
- `sudo sshd -T` : 실제 적용될 설정값 확인



---

## 6. 프로세스

### 이름으로 프로세스 찾기
- Linux: `pgrep -a nginx`
  - 이름에 nginx가 들어간 프로세스의 PID와 명령줄(해당 프로세스가 실행할 때 쓰인 명령)
  - `ps | grep`보다 간단한 버전
- PowerShell: `Get-Process nginx`

### 종료대상 지정
`kill PID`
- PID를 지정해 종료 요청
`pkill 프로세스명`
- 프로세스 이름으로 찾아 종료
`pkill -f 문자열`
- 실행 명령줄 전체에서 문자열을 검색해 종료

### 프로세스를 부모-자식 트리로 보기 (Linux)
`ps -ef --forest | grep -A3 '[n]ginx: master'`
- nginx master 프로세스와 그 자식(worker)들을 트리 모양으로 보여줘라
- ps : 지금 실행 중인 프로세스 목록 (process status)
- -e : 다른 사용자나 시스템이 띄운 것까지 전부
- -f : full. 자세히
- --forest : 부모-자식 관계를 트리 구조로
- grep -A3 : 찾은 줄과 그 뒤 3줄
- 'nginx: master' : 따옴표로 감싸야 공백 포함한 한 문자열로 받아들임
- [n] : grep도 프로세스라서 ps 목록에 같이 찍힘
  - 정규식 [n]은 글자 n 하나라서 실제로는 nginx를 찾지만,
  - grep 자기 자신은 `[n]ginx: master`라고 찍히므로 결과에서 빠짐

### 계속 같은 출력 시키기
`yes > /dev/null &`
- yes : 계속 y를 출력시킴
- /dev/null : 출력 버림
- & : 백그라운드에서 실행

### 프로세스, cpu, 메모리 사용 상태 확
`{ date; uptime; top -bn1 | head -12; echo; } | tee -a ~/evidence/day04/load.txt`
- date : 현재 날짜와 시간
- top : 리눅스에서 지금 돌고 있는 프로세스를 실시간으로 보여줌
  - -b : batch 모드. 화면갱신 없이 텍스트로 출력
  - -n1 : 1번만 찍기
  - | head -12 : 그 중 위의 12줄만
- tee -a : 여러번 실행시 앞의 기록 지우지 않음 (동일한 이름의 파일 있을때 그 뒤에 이어서 작성)
- { ... ; } : 여러 명령의 출력을 하나로 묶음

### 파일을 입력으로 받아 백그라운드 실행
`sleep 3600 < /var/tmp/big.bin &`
- sleep 3600 : 1시간동안 아무것도 하지않고 기다리게 시킴.
- < /var/tmp/big.ban : 해당 파일을 sleep의 입력으로 사용해라.



---

## 7. 네트워크 · 포트

### 열린 포트와 그 포트를 쓰는 프로세스
- Linux: `sudo ss -tulpn`
  - -t, -u : TCP, UDP
  - -l : listen(접속을 기다리는) 포트만
  - -p : 그 포트를 쓰는 프로세스
  - -n : 이름 대신 숫자로
- PowerShell:
  - `netstat -ano` : 포트와 PID
  - `Get-NetTCPConnection -State Listen` : 기다리는 TCP 포트만 (OwningProcess = PID)

### 간단한 HTTP 서버 실행
`sudo python3 -m http.server 80 &`
- python3 -m http.server : python 내장 HTTP 서버 실행

### 웹 요청 보내기
- Linux: `curl localhost`
  - curl : 웹 요청을 보내는 도구
  - VM 안에서 실행하면 localhost = VM 자기 자신
  - 웹 요청 기본 포트가 80이라 `curl localhost:80`과 같음
  - 80번 포트는 nginx가 기다리고 있으므로(nginx 설정의 listen 80)
    = 나 자신에게 설치된 nginx에게 웹페이지를 달라고 하고 응답 받아와라!
  - -I : 본문 말고 응답 헤더만
  - -v : verbose 상세히 출력해달라
  - -s : silent. 조용히 실행. 불필요한 출력 숨기기
  - --max-time 5 : 요청 전체의 최대 실행 시간을 5초로 제한
- PowerShell: `curl.exe http://127.0.0.1:8080`
  - 주의: PowerShell 5.1에서 그냥 `curl`은 진짜 curl이 아니라 `Invoke-WebRequest`의 별칭. `.exe`를 붙여야 진짜 curl
  - `curl.exe -I ...` : 헤더만

### 가상 네트워크 인터페이스에 대한 IP 주소 / 라우팅
`sudo ip link add dummy0 type dummy`
- `ip link add dummy0` : dummy0 이라는 이름의 새로운 가상 네트워크 장치를 추가
- `type dummy` : 장치종류를 dummy로 지정 -> 실제 물리 랜카드 없이 커널 내부에서만 동작. 전송되는 패킷을 별도의 외부 전송 없이 폐기.


### 이름에 해당하는 IP 확인
`sudo getent hosts ubuntu.com`
- getent : 시스템에 등록된 정보 찾아보기

`sudo ip link set dummy0 up`
- `ip link set dummy0 up` : 해당 가상 네트워크 장치를 활성화시킴

`sudo ip addr add 192.0.2.10/24 dev dummy0`
- `ip addr add` : 네트워크 인터페이스에 IP 주소를 할당
- `dev` : 다음의 인터페이스에 해당 IP 주소 할당.

`sudo ip link del dummy0`
- `ip link del` : 해당 네트워크 인터페이스 삭제



---

## 8. 사용자 · 그룹 (Linux)

### 그룹 / 사용자 만들기
```bash
sudo groupadd 그룹명
sudo useradd -m -s /bin/bash -G 그룹명 사용자명
sudo passwd 사용자명
```
- -m : 홈 디렉터리 /home/사용자명 생성
- -s /bin/bash : 로그인 셸을 bash로
- -G 그룹명 : 보조 그룹으로 해당 그룹에 넣기
- passwd : 비밀번호 설정

### 사용자나 그룹 정보 찾기
- `getent group 그룹명` : 그룹 목록에서 해당 그룹 찾기
- `getent passwd 사용자명` : 사용자 목록에서 해당 사용자 찾기
- `getent passwd` : 서버의 모든 사용자
- getent = get entries : 시스템에 등록된 정보 목록에서 찾아서 보여줌

### 사람 계정만 보기
`getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3, $6, $7}'`
- `:` 기준으로 칸을 나누고, 3번째 칸(UID)이 1000 이상 65534 미만인 것만
- $1 이름, $3 UID, $6 홈 디렉터리, $7 로그인 셸 출력

### 다른 사용자로 명령 실행
`sudo -u 사용자명 명령`
- 예: `sudo -u labuser whoami`

### sudo 비밀번호 기억 지우기
`sudo -k` : 다음 sudo 때 비밀번호를 다시 묻게 함 (자리 비울때 유용!)

### sudo 인증 유효 시간 갱신
`sudo -v`
- -v : validate. 비밀번호 미리 입력 (스크립트가 너무 길때 미리 입력)



---

## 9. SSH

### SSH 키 만들기
- PowerShell, Linux 둘 다: `ssh-keygen -t ed25519 -C "mintaka@windows"`
  - -t ed25519 : 키 종류. 짧고 안전
  - -C "..." : 주석 (어느 키인지 알아보기용)

### 공개키를 서버에 등록 (+ 해당 계정만 쓸 수 있게 권한 설정)
- PowerShell:
  ```powershell
  type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh -p 2222 mintaka@127.0.0.1 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
  ```
  - type 파일링크 : 파일의 내용을 화면에 출력 (Get-Content의 별칭)
  - $env:USERPROFILE : 환경변수에서 특정 변수를 가져올건데 그게 사용자의 홈 디렉터리
  - ssh로 접속하는데 2222 포트를 쓰고 mintaka@127.0.0.1 사용. 그리고 따옴표 안의 내용 수행하기
  - 따옴표 안은 서버(Linux)에서 실행되므로 - 접속 후 실행할 명령어 - `&&`가 PowerShell 5.1에서도 문제없음
- Linux: `ssh-copy-id -p 2222 mintaka@127.0.0.1` (위 과정을 한 번에 해 줌)

### ssh 설정 바꾼 뒤 (Linux)
`sudo sshd -t && sudo systemctl reload ssh`
- 문법 검사 이상없으면 설정 변경 적용 위해 시스템 리로드

---

## 10. VirtualBox (PowerShell)

### VBoxManage 경로를 변수에 저장
`$VBox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"`
- 이후 `& $VBox ...`로 짧게 실행
- 앞의 & : 따옴표로 된 경로를 프로그램으로 실행해라

### 포트포워딩 규칙 추가
`& $VBox controlvm "app-01" natpf1 "http,tcp,127.0.0.1,8080,,80"`
- controlvm : $VBox야 켜져 있는 VM app-01을 컨트롤해라
- natpf1 : nat = NAT, pf = port forwarding, 1 = 1번 네트워크 어댑터
  - 컨트롤 어떻게하냐면, NAT 방식인 1번 어댑터에 포트포워딩 규칙을 추가해라
- "http,tcp,127.0.0.1,8080,,80"
  - 순서: 이름, 프로토콜, 호스트 IP, 호스트 포트, 게스트 IP, 게스트 포트
  - 호스트 = 내 노트북, 게스트 = VM
  - 이름은 http, 노트북 127.0.0.1:8080으로 들어온 TCP 요청을 VM의 80으로 전달

### VM 상태와 로그 확인
`& $VBox showvminfo app-01 --log 0 | Select-Object -Last 40`
- --log 0 : 가장 최근 로그 파일
- Select-Object -Last 40 : 마지막 40줄만 (`tail -n 40`과 같음)

### 스냅샷 생성 (복구 기준점 저장)
`& $VBox snapshot ops-01 take ops-01-clean`
- snapshot VM이름 take 스냅샷이름 : 현재 VM 상태의 스냅샷 생성

### Host-only 네트워크 카드 조회
`& $VBox list hostonlyifs` 
- `ifs` = interfaces
- 내 pc(Windows)에 있는 HOST-ONLY 네트워크 카드 목록을 보는 명령어

## VM 설정 변경
`& $VBox modifyvm app-01 --nic2 hostonly --hostonlyadapter2 "VirtualBox Host-Only Ethernet Adapter"`
- modifyvm vm이름 : 해당 vm의 설정 변경시키기
- --nic2 hostonly : (Network Interface Card) 2번자리에 Host-only 네트워크 카드 달기 -> 1번 자리에 이미 NAT 카드가 있기 때문
- --hostonlyadapter2 "VirtualBox~" : 2번자리가 host-only일 때, "VirtualBox~" 네트워크 카드와 연결하기. 


---

## 11. 디스크, 파일시스템 

### 디렉터리별 용량 및 inode 사용량 확인
`sudo du -xhd1 /var | sort -h`
`sudo du --inodes -xd1 / | sort -n`
- du : 폴더가 실제로 차지한 용량 확인 (disk usage)
- -- inode : inode 개수 확인
- -x : 해당 경로와 같은 파일 시스템에 있는것만 계산.
  -> 리눅스에서는 폴더 경로가 하위라고 해서 반드시 같은 파일 시스템에 있는건 아니라고!
- -d1 : 한단계 아래 폴더까지 표시
- sort -h: 크기순 정렬
- sort -n : 숫자 기준 정렬

### 논리 볼륨(LV) 용량 확장
`sudo lvextend -r -l +100%FREE /dev/ubuntu-vg/ubuntu-lv`
- LV 용량 늘리기
- -l +100%FREE : free 부분의 100%를 더하기
- -r : 파일시스템도 같이 늘리기
  -> 파일시스템은 lv를 늘리기 전 크기로 알고 있기 때문에 반드시 추가해주어야 함.

### 지정한 크기의 파일 생성
`sudo fallocate -l 50M /var/tmp/small.img`
- fallocate : 지정한 크기의 빈 파일을 빠르게 만들때 사용
- touch, vi 와 달리 low-level 도구. 여기엔 dd도 속하는데 fallocatae가 dd보다 빠르다.

### 파일 시스템 생성
`sudo mkfs.ext4 -F -N 128 /var/tmp/small.img`
- mkfs.ext4 : ext4 파일 시스템을 생성
- -F : 강제로. 원래 해당 명령어는 블록장치에 파일시스템을 만드는건데 여기서는 일반 파일 대상이므로 그냥 진행하라는 의미.
- -N 128 : inode를 128개만 만들기
- 이 때 fallocate를 먼저 하는 이유는 디스크 공간을 사전 확보에서 실패를 미리 발견하기 위해서.

### Loop 장치 마운트
`sudo mkdir -p /mnt/small && sudo mount -o loop /var/tmp/small.img /mnt/small`
- -o loop : 해당 파일을 가짜 디스크(loop)로 만들어서 연결하기.

### 삭제된 파일을 계속 점유하는 프로세스 확인
`sudo lsof +L1`
- lsof (list open files) : 열려있는 파일 목록 출력
- +L1 : 링크 수가 1 미만인 것만. 
  - 보통 파일은 파일이름 디렉터리에서 inode를 가리키는 링크가 하나씩은 있기 때문에 적어도 1 이상. 
  - rm 으로 파일이름 디렉터리에서 해당 파일이름을 지운 파일만이 0이기 때문
`sudo lsof /var/tmp/.cache-data.bin`
- .cache-data.bin 파일을 계속 점유하는 프로세스 확인



----


day11

`& $VBox showvminfo ops-01 --machinereadable | Select-String 'CfgFile|storagecontroller|\.vdi|"none"'`
- --machinereadable : 프로그램이 읽기 좋은 형식. name="ops-01" 형식.
- 정규식
  - | 또는
  - \. : .만 쓰면 아무 글자 하나라는 의미가 되기 때문에 앞에 \를 써서 진짜 점으로 인식시킴




가상디스크파일
- .vdi
- VM의 하드디스크 역할을 하는 파일
- VM 내에서는 진짜 디스크처럼 보이지만 Windows에서는 그저 파일 하나.

"SATA-0-0"="D:\\VirtualBox\\VMs\\ops-01\\Snapshots/{8de67bca-4df0-41d9-95ca-fe522f4d1cda}.vdi"
- SATA : 컨트롤러 이름
- 0 : 포트 번호
- 0 : 장치 번호 - 해당 포트에 연결된 드라이브의 번호. 

`& $VBox storagectl ops-01 --name "SATA" --portcount 2`
- storagectl 이름 : 이름의 컨트롤러 설정을 바꿔라.

`& $VBox createmedium disk --filename "D:\VirtualBox\VMs\ops-01\ops-01-backup.vdi" --size 20480` 
- createmedium disk : 가상 디스크를 새로 생성

`& $VBox storageattach ops-01 --storagectl "SATA" --port 1 --device 0 --type hdd --medium "D:\VirtualBox\VMs\ops-01\ops-01-backup.vdi"`
- storageattach 이름 : 이름에 저장장치 연결
- --storagectl : 컨트롤러 지정
- --medium : 방금 만든 파일

`sudo parted /dev/sdb --script mklabel gpt mkpart backup ext4 0% 100%`
- parted : 디스크 파티션을 나누거나 관리해라
- --script : 중간에 묻지 않고 실행
- mklabel gpt : 파티션 목록표를 GPT 방식으로 생성
- mkpart backup ext4 0% 100% : 이름은 backup. ext4로 사용할 예정이고 시작은 0% ~ 끝은 100%인 파티션을 생성

`sudo mkfs.ext4 -L backup /dev/sdb1`
- mkfs.ext4 : make filesystem
- -L backup : 해당 파일시스템에 backup 이라는 label 붙임

`sudo blkid /dev/sdb1`
- blkid : 특정 파티션의 식별정보를 조회

`echo "UUID=실제확인한UUID /srv/backup ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab`
- /etc/fstab은 부팅시 os가 해당 위치에 적힌 설정 파일을 읽고 마운트한다.
- 즉, 직접 sudo mount~ 로 하면 현재는 마운트가 되지만 재부팅시 사라짐.

`sudo findmnt --verify`
- /etc/fstab에 오타나 잘못된 옵션등 문제가 있는지 미리 검사

`sudo mount -a && df -h /srv/backup`

`df -hT`와 `lsblk -f`로 확인
