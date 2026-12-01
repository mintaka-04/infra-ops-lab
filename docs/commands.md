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
