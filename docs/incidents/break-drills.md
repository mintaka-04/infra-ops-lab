## 장애 1 - 80번 포트 점유 (정답 3번)
- 시각(UTC): 발생 07:04 → 복구 07:30
- 증상: curl은 200 OK인데 Server 헤더가 nginx가 아니라 Python
- 확인: ss → 80번을 python3(pid 1422)이 사용 / journal → nginx 중지 후 재시작 때 Address already in use
- 원인: nginx가 중지된 사이 root가 켠 python3이 80번을 차지
- 조치: (임시) python3 종료, nginx 시작 / (근본) 누가 왜 켰는지 확인. 이번엔 break.sh가 한 번 켠 것



## 장애 4: 잘못된 nginx 설정 파일
- 증상: curl이 80번 포트에 연결하지 못함 (Failed to connect)
- 확인한 것: `systemctl status nginx`에서 failed 상태와 로그 확인 → zz-change.conf 1번 줄의 unknown directive → `ls -l`, `cat`으로 소유자(root)와 내용 확인
- 원인: conf.d에 nginx가 모르는 지시어(invalid_directive)가 든 파일이 있어, 시작 전 설정 검사에서 실패함
- 조치: 파일을 설정 폴더 밖으로 옮김 → `nginx -t` 통과 → nginx 시작 → curl 200 OK 확인
- 걸린 시간: 약 16분 (06:00:30~06:16:47 UTC)



## 장애 1: nginx 중지
- 시각(UTC) : 발생 06:27 -> 복구 06:33
- 증상: curl이 80번 포트에 연결하지 못함 (4번과 같음)
- 확인한 것: `systemctl status nginx`가 failed가 아니라 inactive, 로그에 에러 없이 Stopped → 같은 시각 전체 로그에서 mintaka가 sudo로 break.sh를 실행한 직후 nginx가 중지된 것 확인 확인
- 원인: 에러가 아니라 누군가 nginx를 중지함
- 조치: nginx 시작 → curl 200 OK 확인


## 장애 5: 디스크 가득 참
- 시각(UTC) : 발생 06:57 -> 복구 07:29
- 증상: 웹은 200 OK로 정상이지만 `/` 사용률 100%, 여유 30MB. 새 파일이나 로그를 쓰지 못할 위험
- 확인한 것: nginx 상태·포트·로그 정상 → `df -h`로 `/` 100% 확인 → `du`로 폴더를 좁혀 /var/tmp/.cache-data.bin(17G) 발견
- 원인: break.sh가 만든 17GB 파일이 디스크를 채움
- 임시 조치: 사용 중인 프로세스를 확인한 뒤 파일 삭제 → 24%로 감소
- 근본 조치: 만든 프로그램과 이유 확인, 크기 제한, 디스크 사용률 알림


## 장애 2 : 권한 변경됨
- 시각(UTC) : 발생 07:51 -> 복구 07:57
- 증상: curl 연결은 확인했으나 403 응답이 옴
- 확인한 것: /var/log/nginx/error.log 로그 확인 -> 로그의 /var/www/html/index.nginx-debian.html" failed (13: Permission denied) -> 해당 파일의 권한 확인
- 원인: index.nginx-debian.html 파일의 권한이 000으로 www-data가 읽지 못함
- 조치: chmod 644로 권한 변경 → curl 200 OK 확인
