# Infrastructure Operations Lab
 
VirtualBox VM에서 Linux 서버를 직접 운영하며 장애를 재현하고 진단하는 홈랩입니다.
[Moodot 포트폴리오](https://cloud-portfolio-lyart.vercel.app/project/bottleneck_experiments)에서 정리한 운영상 한계(백업·복구 미검증 등)를 직접 확인하려고 시작했습니다.
 
## 지금까지 한 것
- **서버 기본 운영:** SSH 키 인증과 비밀번호 로그인 차단, 사용자·그룹 권한(setgid), Nginx와 systemd, 로그 확인
- **장애 재현과 진단:** CPU 부하, OOM, inode 고갈, 삭제 후에도 열린 파일, 포트 충돌, DNS·HTTP 실패
- **실제 장애 대응:** 실습 중 발생한 VM 커널 패닉 원인 추적
 
## 다음 단계
PostgreSQL 백업을 별도 VM에 보관하고, 복구 훈련으로 RTO·RPO 측정
 
## 구성
- `docs/daily/` 날짜별 작업 일지 (한 일 → 막힌 것 → 원인 → 해결)
- `docs/` 개념 정리와 명령어 정리
- `evidence/` 명령 실행 결과 원본
 
