# 2026-12-05 · app-01 부팅 중 커널 패닉

## 요약
VM 부팅 중 커널 패닉으로 멈춤. VirtualBox가 Hyper-V를 거쳐 실행되는
NEM 모드가 원인으로 추정됨.

## 증상
- start-vm.bat 실행 후 SSH 대기 상태가 계속됨
- VM 화면을 띄워 확인하니 부팅 32초 시점에 커널 패닉
  `Kernel panic - not syncing: Fatal exception in interrupt`
- 패닉 후 VM은 멈춘 채 응답 없음 -> 커널이 멈춰서 정상 종료(acpipowerbutton)가 불가능하므로 poweroff로 강제 종료

## 확인한 것
1. 패닉 화면 (evidence/day05/kernel-panic.png)
   - RIP: exc_page_fault+0xd → 메모리 오류를 처리하는 코드 자체에서 죽음
   - RSP와 CR2가 8바이트 차이 → 예외 처리용 스택 근처에서 실패
   - ENTRY_TRAMPOLINE, fffffe... 주소 → CPU 예외를 받는 가장 낮은 단계
   - → nginx나 설정 문제가 아니라 가상 CPU 환경 문제로 판단
2. VirtualBox 로그 (evidence/day05/nem-mode.txt)
   - `Falling back to NEM: VT-x is not available`
   - `Snail execution mode is active!`
   - → 하드웨어 가속을 못 쓰고 Hyper-V를 거쳐 실행 중

## 원인
WSL2 때문에 Windows Hyper-V가 켜져 있어서, VirtualBox가 VT-x를 직접
쓰지 못하고 NEM 모드로 동작. 이 모드는 느리고 불안정할 수 있음.

## 이전에 있던 신호 (놓친 것)
- Day 3: 부팅에 1분 24초 소요 (initrd 27초, 디스크 인식 34초)
- 그때 거북이 모드를 의심했지만 "문제 생기면 고치기"로 미뤘음

## 조치
- 즉시: `controlvm app-01 poweroff`로 강제 종료
- 해결: ___ (A. Hyper-V 끄기 / B. 유지 + vCPU 1개 등 중 선택)
- 결과: ___

## 배운 점
- 커널 패닉은 디스크에 기록이 안 남음 → 화면이 유일한 증거
  → headless로만 켰으면 원인을 못 봤을 것
- 증상(느린 부팅)과 장애(패닉)가 같은 원인일 수 있음
- ___ (직접 한 줄)
