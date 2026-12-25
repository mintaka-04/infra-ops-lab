# 가상화 (VirtualBox)

## Windows에서 VM의 IP(10.0.2.15)로 바로 접속할 수 없는 이유는? · Day 1
10.0.2.15는 VirtualBox NAT 안에서만 쓰는 주소기 때문에 Windows에서는 해당 주소를 식별할 수가 없음.
NAT은 나가는 것만 가능하고 들어오는 것은 막기 때문에, 포트포워딩으로 들어오는 곳을 따로 지정해주어야 함.

## VirtualBox 네트워크 방식 · Day 1
Q. VM 네트워크는 왜 NAT가 기본이고, 이 홈랩은 왜 NAT + Host-only인가?
- NAT는 VM이 인터넷으로 나가기만 하고 바깥에서는 못 들어와서 안전한 기본값이다.
- 이 홈랩은 NAT로 인터넷(패키지 설치)을 쓰고, Host-only로 VM끼리 통신하고 Windows에서 바로 접속한다.
- 브리지는 집 네트워크에 VM이 노출돼서 쓰지 않는다.

## headless 실행 · Day 3
- 화면없이 실행한다는 뜻.


## Host-only 네트워크 · Day 10
- NAT만 있으면 VM끼리 통신이 어려워서 Host-only 네트워크 카드를 하나 더 추가.
- Host-only 네트워크 카드는 VirtualBox가 만들고 관리. 내 노트북의 Windows에 붙어있음.

---
- Hyper-V·NEM(거북이 모드)과 커널 패닉 → docs/incidents/2026-12-05-kernel-panic.md
- NEM 모드에서 CPU 부하 실험이 안 된 이유 → cpu-memory.md "실험 안전장치"
