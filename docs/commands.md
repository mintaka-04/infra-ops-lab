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
- sudo journalctl -u ssh --since "2026-12-01 21:45" --until "2026-12-01 22:00"
`-u ssh` : ssh 서비스의 로그만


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