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

## 조치 과정
1. 즉시: 커널이 멈춰 정상 종료(acpipowerbutton)가 불가능하므로
   `controlvm app-01 poweroff`로 강제 종료
2. Hyper-V를 끈 부팅 항목 추가 시도 (bcdedit /copy, hypervisorlaunchtype off)
   - 부팅 항목은 정상 적용 확인 (bcdedit /enum: {current}, Off)
   - 그런데도 VirtualBox 로그에 여전히 NEM(Snail) 모드
   - msinfo32 확인: 가상화 기반 보안 "실행 중", "하이퍼바이저가 검색되었습니다"
   - → 메모리 무결성(VBS)이 하이퍼바이저를 따로 띄우고 있었음
3. 결정: 메모리 무결성(보안 기능)은 유지, NEM 모드를 그대로 감수
   - 추가한 부팅 항목은 삭제 (bcdedit /delete)
   - 그 밖의 설정은 변경하지 않음

## 결과
- 재시작 후 정상 부팅 확인
- 이후 패닉 재발 시: vCPU 2 → 1 축소, VirtualBox 업데이트 순으로 검토


## 배운 점
- 커널 패닉은 디스크에 기록이 안 남음 → 화면이 유일한 증거
- 설정을 바꿨으면 "적용됐는지"와 "효과가 있는지"를 따로 확인해야 함
  (부팅 항목은 Off였지만 하이퍼바이저는 여전히 실행 중이었음)
- 관리자 권한 없이 bcdedit 실행 → 액세스 거부. 권한부터 확인
- 컴퓨터를 수박 겉핥기로만 쓰고 있었다는걸 깨달음. 