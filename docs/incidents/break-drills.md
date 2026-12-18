## 장애 1 - 80번 포트 점유 (정답 3번)
- 시각(UTC): 발생 07:04 → 복구 07:30
- 증상: curl은 200 OK인데 Server 헤더가 nginx가 아니라 Python
- 확인: ss → 80번을 python3(pid 1422)이 사용 / journal → nginx 중지 후 재시작 때 Address already in use
- 원인: nginx가 중지된 사이 root가 켠 python3이 80번을 차지
- 조치: (임시) python3 종료, nginx 시작 / (근본) 누가 왜 켰는지 확인. 이번엔 break.sh가 한 번 켠 것