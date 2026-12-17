#!/usr/bin/env bash

# -e : 명령어 실패시 거기서 멈춤. (errexit)
# -u : 없는 변수시 에러 (nounset)
# -o pipefail : o = option. 뒤에 오는 옵션 켜기. pipeline -> 파이프(A의 출력을 B로 넘기는 것)가 중간에 하나만 실패해도 전체를 실패처리
set -euo pipefail


# [ ] : 조건검사. 맞으면 성공, 틀리면 실패.
# id -u : user. 현재 사용자의 번호 (UID) 만 출력
# root의 번호가 항상 0이기 때문에, 현재 사용자가 root인지를 확인.

# || : 앞이 실패시 뒤를 실행
[ "$(id -u)" -eq 0 ] || { echo "sudo로 실행하세요"; exit 1; }

# && : 앞의 것 성공시 뒤도 실행.
# $# : 스크립트 뒤에 붙인 값의 개수 (즉, 해본 장애 개수)
[ $# -ge 6 ] && { echo "6가지를 다 해 봤어요"; exit 0; }

# 안 해본 번호가 나올 때까지 다시 뽑는다
# $* : 스크립트 뒤에 붙인 값들을 한줄로 이어붙인것.
# *" $n "* : 여기서 앞 뒤의 *는 앞뒤에 아무 글자나 와도 된다는 의미.
while :; do
    n=$((RANDOM % 6 + 1))
    [[ " $* " == *" $n "* ]] || break
done

case $n in in
    1) systemctl stop nginx ;;
    2) chmod 000 /var/www/html/index.nginx-debian.html ;;  # 권한 전부 없앰
    3) systemctl stop nginx
       nohub python3 -m http.server 80 >/dev/null 2>&1 &    # nohup = no hangup. 터미널 닫아도 프로그램 안꺼짐. 파이썬이 이 파일보다 더 오래 실행되어야하기 때문.
       sleep 1; systemctl start nginx || true  ;;   # 위에서 -e 옵션 있어서 여기서 에러나도 넘어가기 위해 true 사용.
    4) echo "invalid_directive;" > /etc/nginx/conf.d/zz-change.conf
       systemctl restart nginx || true ;;
    5) avail=$(df --output=avail -B1M / | tail -1)  # / 디스크의 남은 용량(MB)에서 숫자만
       fallocate -l $((avail - 30))M /var/tmp/.cache-data.bin ;; # file+allocate. avail-30 크기의 해당 파일 생성.
    6) echo "192.0.2.1 ubuntu.com" >> /etc/hosts ;;
esac

# -Is : iso 형식 출력. second 까지.
echo "$n $(date -Is)" > /root/.last-fault
echo "장애를 하나 주입했습니다. 증상부터 확인하세요."