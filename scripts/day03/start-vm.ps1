# ===== 여기만 본인 환경에 맞게 수정 =====
$VMName = "app-01"        # VBoxManage list vms 로 확인한 이름
$User   = "mintaka"      # VM 리눅스 계정
$Port   = 2222            # 포트포워딩한 호스트 포트
# ========================================

$VBox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

# ===================SSH 서버가 실제로 응답하는지 확인 (응답이 "SSH-"로 시작하면 준비 완료)===================
function Test-SshReady($port) {
    try {

        <#
        New-Object  새로 만들어라!
        System.Net.Sockets.TcpClient  TCP 연결을 하는 클라이언트. 다른 컴퓨터(VM)의 특정 포트에 접속 할 수 있음.
        #>
        $client = New-Object System.Net.Sockets.TcpClient
        $client.Connect("127.0.0.1", $port)
        $stream = $client.GetStream()

        <#
        최대 3초 까지만 기다리기. (설정 없을 경우 영원히 기다림)
        64 byte의 빈 객체를 하나 만들고,
        $stream 에서 읽어서 $buf의 0에서부터 64칸까지 채우기 -> $n은 실제로 몇 칸 채웠는지
        그리고 연결 닫음.
        #>
        $stream.ReadTimeout = 3000
        $buf = New-Object byte[] 64
        $n = $stream.Read($buf, 0, 64)
        $client.Close()

        <#
        [Text.Encoding] 라는 도구 상자에서
        :: ASCII  ASCII라는 도구(번역기)를 꺼냄
        그리고 그 도구의 기능 중 바이트를 글자로 바꾸는 기능을 사용. 0부터 $n까지.

        -like 문자열이 다음의 패턴과 맞는지 확인
        "SSH-*" SSH-로 시작하는지.
        #>
        return ([Text.Encoding]::ASCII.GetString($buf, 0, $n) -like "SSH-*")
    } catch {
        return $false
    }
}

# ===============1. VM 켜기 (이미 켜져 있으면 건너뜀)==============

# runningvms = 현재 켜져있는 vm 목록만. vms = 전체 vm 목록.
$running = & $VBox list runningvms

<# 
`(백틱)으로 따옴표를 붙인 이유는 app-010도 true로 판단될 수 있기 때문.
-match는 목록 안에 해당 문자열이 있을 경우 true.
    match 오른쪽에 오는건 항상 정규식.
    그리고 정규식에서 . * + ? ( ) [ ] 등은 의미를 갖는다
[regex]는 정규식 관련 기능 모음
:: 는 해당 기능 모음에서 기능을 꺼낸다는 의미
Escape 는 꺼낸 기능의 이름 
  : 해당 문자열의 저런 특스문자에 \를 붙여서 일반 글자라고 표시 해주는 기능
#> 
if ($running -match [regex]::Escape("`"$VMName`"")) {
    Write-Host "VM이 이미 켜져 있어요."
} else {
    Write-Host "VM을 headless로 켜는 중..."

    <# 
    &로 시작하면 해당 문자열이 가리키는 프로그램을 실행하라는 의미
        즉, PowerShell 에게 $VBox를 실행하라는 명령
        startvm은 $VBox 에게 vm을 켜라는 명령
    #>
    & $VBox startvm $VMName --type headless

    # $LASTEXITCODE 는 바로 직전에 실행한 프로그램이 끝나면서 남긴 결과 번호.
    # 즉, 이게 -ne. 0이 아니면. 즉, 실패하면.
    if ($LASTEXITCODE -ne 0) {
        Write-Host "VM을 켜지 못했어요. VM 이름을 확인하세요."
        exit 1
    }
}

# =================== 2. 부팅이 끝나서 SSH가 열릴 때까지 기다리기 (최대 2분)================

# -NoNewline 은 출력 후 줄을 바꾸지 말라는 옵션
Write-Host "부팅 기다리는 중..." -NoNewline

# 얼마나 기다렸는지 기록해두는 변수
$waited = 0

# $Port로 연결해서 SSH-로 시작하는게 오지 않으면 계속 반복
while (-not (Test-SshReady $Port)) {

    # Start-Sleep 잠깐 멈춰있기.
    # -Seconds 3  3초 동안
    Start-Sleep -Seconds 3
    $waited += 3
    Write-Host "." -NoNewline

    # -ge  greater equal
    if ($waited -ge 120) {
        Write-Host "`n2분이 지나도 SSH가 안 열려요. 포트포워딩 설정을 확인하세요."
        exit 1
    }
}
Write-Host " 준비 완료!"

# 3. SSH 접속
ssh -p $Port "$User@127.0.0.1"
