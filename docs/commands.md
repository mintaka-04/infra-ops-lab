- `mkdir -p 경로` : 중간 경로 없으면 만들고, 있으면 상관없고
- `apt update` / `apt upgrade' : 목록 갱신 / 실제 업그레이드
- `uname -r' : 지금 실행중인 커널 버전
- `cat /var/run/reboot-required` : 있으면 재부팅 필요(업그레이드 됐다!)
- `cat /etc/os-release` : ubuntu 버전 확인
- `scp -P 2222 -r 원격주소:경로 .  :ssh로 파일 복사해옴

## 시스템 정보 한 번에 저장
명령 7개를 차례로 실행해서, 명령 이름과 결과를 한 파일에 저장한다.
for c in "cat /etc/os-release" "uname -r" "hostnamectl" "uptime" "ip -br addr" "ip route" "df -h /"; do
  echo "\$ $c"; eval "$c"; echo
done | tee ~/evidence/day01/system.txt

## 서비스 상태 확인하고 저장
- `systemctl status 서비스이름` : 서비스가 켜져 있는지, 언제부터 켜져 있었는지, 최근 로그 10줄
- `--no-pager` : 페이지 화면 없이 바로 출력 (파일로 저장할 때 필요)
- `명령 | tee 파일` : 결과를 화면에도 보여 주고 파일에도 저장
- 예: `systemctl status ssh --no-pager | tee ~/evidence/day01/ssh-status.txt`


## 리눅스 시스템 로그 검색
`sudo journalctl -u ssh --since "2026-12-01 21:45" --until "2026-12-01 22:00"`
- -u 옵션 : 해당 서비스에 대한 로그만.
- journalctl : systemd가 관리한 프로세스들의 켜고 끈 기록.


## 사용자, 그룹 생성
`sudo group add 그룹명`
`sudo useradd -m -s /bin/bash -G 그룹명 사용자명`
  - -m 옵션 : 홈 디렉터리 /home/labuser 생성
  - -s /bin/bash : 로그인 쉘을 bash로 할 것
  - -G 그룹명 : 보조 그룹으로 해당그룹에 넣기
`sudo passwd 사용자명`


## 사용자나 그룹을 찾아서 정보 보여주기
`getent group 그룹명`
`getent passwd 사용자명`
- getent = get entries : 시스템에 등록된 정보목록에서 찾아서 보여줌.
- 즉, group 그룹명은 그룹목록에서 해당 그룹 찾아주는거고, passwd 사용자명은 사용자 목록에서 해당 사용자 찾아주는 것

## 서버에 있는 모든 사용자들
`getent passwd`

## 사람 계정만 보기
`getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1, $3, $6, $7}'`
- 해당 목록에서 : 기준으로 칸을 나누고 3번째 칸(uid)가 1000 이상이고 54423미만인 것만, $1, $3, $6, $7 출력


## 해당 디렉토리 및 파일 소유자/그룹 변경
`sudo chown 소유자:그룹 적용할파일이나폴더이름`


## 해당 디렉토리나 파일 권한 변경
`sudo chmod 바꿀권한숫자 적용할파일이나폴더이름`


## 다른 사용자인척 하기
`sudo -u 사용자명`

## ssh 사용자키 생성
(powershell)
`ssh-keygen -t ed25519 -C "mintaka@windows"`
- -C " " 안은 주석
- -t ed25519 : 키 종류. 짧고 안전.

## 공개키를 서버에 접속해서 등록 및 해당 계정만 사용가능하도록 권한 변경
`type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh -p 2222 mintaka@127.0.0.1 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"`


## 문자열 검색 명령어
`sudo grep -ri 검색할문자열 파일명`
- 해당 파일 안에서 검색할문자열이 포함된 줄을 찾아줌
- -r 옵션 : 디렉터리안 모든 파일 검색
- -i 옵션 : 대소문자 무시


## 문법 검사
`sudo sshd -t`

## 시스템리로드 (설정 변경 적용)
`sudo systemctl reload ssh`


## 열린 포트와 해당 포트 사용하는 프로세스 보기
`sudo ss -tulpn`
- -t, -u 옵션 : 각각 TCP, UDP
- -l 옵션 : listen(접속을 기다리는) 포트만
- -p : 해당 포트를 쓰는 프로세스
- -n : 이름대신 숫자로





## 부팅시 nginx 자동 켜짐 등록
`sudo systemctl enable --now nginx`
- systemctl : systemd 에게 서비스 관련 일을 시킴
- enable : 부팅시 자동으로 켜지게 등록
- --now 옵션 : 등록하면서 지금 바로 켜기.

## curl localhost
- curl : 웹 요청을 보내는 도구.
- VM 안에서 실행되기 때문에 localhost = VM
- localhost ( 즉, VM. 자기자신 ) 한테 웹요청하고 응답 받아와라!
  ( 그런데 웹 요청은 기본이 80 포트 사용이어서 )
  = localhost의 80번 포트한테 페이지를 달라고하고 응답 받아와라!
    (그런데 80번 포트는 nginx가 기다리는 포트이므로  ← nginx 설정에 listen 80 으로 되어 있어서)
    = 나 자신에게 설치된 nginx 에게 웹페이지를 달라고 하고 응답 받아와라!
- `curl localhost:80`과 동일
- -I 옵션 : 본문 말고 응답 헤더만


## 포트포워딩
`& "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" controlvm "app-01" natpf1 "http,tcp,127.0.0.1,8080,,80"`
- 앞의 & : VBoxManage를 실행해라.
- controlvm : VBoxManage 한테 켜져있는 vm인 app-01을 컨트롤하라고 해라
- natpf1 : nat = NAT, pf = port forwarding, 1 = 1번 네트워크 어댑터
  - 어떻게 컨트롤하라고 하냐면, 포트포워딩 규칙 추가하라고해. NAT 방식인 1번 어댑터에.
- "http,tcp,127.0.0.1,8080,,80"
  - 무슨 규칙이냐면, 이름, 프로토콜, 호스트IP, 호스트포트, 게스트 IP, 게스트 포트를 나타내는데
    (이 때 호스트는 내 노트북, 게스트는 VM)
  - 이름은 http로 짓고, TCP 요청이 127.0.0.1의 8080으로 들어오면 VM의 80으로 주는 규칙.


## `ps -ef --forest | grep -A3 '[n]ginx: master'`
- : nginx master 프로세스와 그 아래 딸린 프로세스들을 보여줘. 
- ps : 지금 실행중인 프로세스 목록을 보여달라. (process status)
- -e옵션 : 다른 사용자나 시스템이 띄운것까지 전부
- -f옵션 : full. 자세히.
- --forest : 부모-자식 관계를 트리구조로 보여주기
- | 그리고 그 출력을 뒤로 넘겨서
- grep : 원하는 문자열이 있는 줄만 골라낼거야.
- -A3옵션 : after 3. 그리고 찾은 줄 뒤로 3줄 더 보여줘.
- 'nginx: master' 라는 문자열을 원함.(중간 공백이 없으면 nginx: 와 master를 따로 받아들임)
- [n] : grep 도 프로세스라서 ps에 같이 찍히기 때문.
  - [n]은 정규식으로 n이라는 글자 하나로 해석되어 실제로는 nginx를 찾지만, grep이 찾는것은 [n]ginx: master라고 찍히기 때문에 제외 가능.


## `pgrep -a nginx`
`ps | grep` 보다 더 간단한 버전.
이름에 nginx가 들어간 프로세스의 PID와 명령줄(해당 프로세스가 실행될 때 쓰인 명령)을 보여달라는 명령.

## ubuntu가 입력한 비밀번호 잊어버리게 하는 명령어
`sudo -k`


## 설정 검사 후 성공했을때만 reload
`sudo nginx -t && sudo systemctl reload nginx`


## tail 명령어
`sudo tail -n 10`
- 마지막 10줄 보여주기
`sudo tail -f`
- 끝에 새로생기는 로그를 실시간으로 계속 보여주기

##  `ps -ef --forest | grep -A3 '[n]ginx: master'`
nginx master 프로세스와 그 자식(worker)들을 트리 모양으로 보여줘라